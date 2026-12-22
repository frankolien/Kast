use crate::{auth::new_session_token, error::ApiError, routes::ums::UserView, state::AppState};
use actix_web::{HttpResponse, http::StatusCode, post, web};
use domain::{OtpChallenge, OtpPurpose, Phone, User};
use serde::Deserialize;
use serde_json::json;
use std::time::{SystemTime, UNIX_EPOCH};
use uuid::Uuid;

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.service(send_code).service(verify_code);
}

#[derive(Deserialize)]
struct SendBody {
    phone: String,
    purpose: OtpPurpose,
}

#[derive(Deserialize)]
struct VerifyBody {
    challenge_id: Uuid,
    code: String,
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs() as i64)
        .unwrap_or_default()
}

fn new_code() -> String {
    format!("{:06}", Uuid::new_v4().as_u128() % 1_000_000)
}

fn lock_err(what: &str) -> ApiError {
    anyhow::anyhow!("{what} lock poisoned").into()
}

#[post("/otp/send")]
async fn send_code(
    state: web::Data<AppState>,
    body: web::Json<SendBody>,
) -> Result<HttpResponse, ApiError> {
    let phone = Phone::parse(&body.phone)?;
    let now = now();

    let registered = state
        .users
        .read()
        .map_err(|_| lock_err("users"))?
        .values()
        .any(|u| u.phone == phone);
    match (body.purpose, registered) {
        (OtpPurpose::SignUp, true) => {
            return Err(ApiError::Conflict {
                code: "phone_taken",
                message: "This number already has a KAST account.".into(),
            });
        }
        (OtpPurpose::LogIn, false) => {
            return Err(ApiError::Rule {
                status: StatusCode::NOT_FOUND,
                code: "phone_not_registered",
                message: "There's no KAST account with this number.".into(),
                details: None,
            });
        }
        _ => {}
    }

    let mut challenges = state
        .challenges
        .write()
        .map_err(|_| lock_err("challenges"))?;
    if let Some(live) = challenges
        .values()
        .filter(|c| c.phone == phone && c.purpose == body.purpose && c.is_live(now))
        .max_by_key(|c| c.resend_at())
        && now < live.resend_at()
    {
        let retry_after = live.resend_at() - now;
        return Err(ApiError::Rule {
            status: StatusCode::TOO_MANY_REQUESTS,
            code: "otp_resend_too_soon",
            message: format!("Wait {retry_after}s before asking for another code."),
            details: Some(json!({ "retry_after": retry_after })),
        });
    }

    let challenge = OtpChallenge::issue(Uuid::now_v7(), phone, body.purpose, new_code(), now);
    tracing::info!(challenge_id = %challenge.id, phone = %challenge.phone.masked(), "otp issued");

    let mut response = json!({
        "challenge_id": challenge.id,
        "phone_masked": challenge.phone.masked(),
        "expires_in": challenge.expires_at() - now,
        "resend_in": challenge.resend_at() - now,
    });
    if state.echo_codes {
        response["dev_code"] = json!(challenge.code());
    }
    challenges.retain(|_, c| c.is_live(now));
    challenges.insert(challenge.id, challenge);
    Ok(HttpResponse::Created().json(response))
}

#[post("/otp/verify")]
async fn verify_code(
    state: web::Data<AppState>,
    body: web::Json<VerifyBody>,
) -> Result<HttpResponse, ApiError> {
    let now = now();
    let (phone, purpose) = {
        let mut challenges = state
            .challenges
            .write()
            .map_err(|_| lock_err("challenges"))?;
        let challenge = challenges
            .get_mut(&body.challenge_id)
            .ok_or(domain::OtpError::Expired)?;
        challenge.verify(body.code.trim(), now)?;
        (challenge.phone.clone(), challenge.purpose)
    };

    let mut users = state.users.write().map_err(|_| lock_err("users"))?;
    let existing = users.values().find(|u| u.phone == phone).cloned();
    let user = match (purpose, existing) {
        (_, Some(user)) => user,
        (OtpPurpose::SignUp, None) => {
            let user = User::new(Uuid::now_v7(), phone);
            users.insert(user.id, user.clone());
            user
        }
        (OtpPurpose::LogIn, None) => return Err(ApiError::Unauthorized),
    };

    let token = new_session_token();
    state
        .sessions
        .write()
        .map_err(|_| lock_err("sessions"))?
        .insert(token.clone(), user.id);

    Ok(HttpResponse::Ok().json(json!({
        "access_token": token,
        "refresh_token": token,
        "user": UserView::from(&user),
    })))
}
