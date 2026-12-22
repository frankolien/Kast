use crate::{auth::dev_token, error::ApiError, routes::ums::UserView, state::AppState};
use actix_web::{HttpResponse, post, web};
use domain::User;
use serde::Deserialize;
use serde_json::json;
use uuid::Uuid;

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.service(dev_session);
}

#[derive(Deserialize)]
#[serde(rename_all = "snake_case")]
enum SessionKind {
    SignUp,
    LogIn,
}

#[derive(Deserialize)]
struct DevSessionBody {
    kind: SessionKind,
}

#[post("/dev/session")]
async fn dev_session(
    state: web::Data<AppState>,
    body: web::Json<DevSessionBody>,
) -> Result<HttpResponse, ApiError> {
    let mut users = state
        .users
        .write()
        .map_err(|_| anyhow::anyhow!("users lock poisoned"))?;
    let user = match body.kind {
        SessionKind::LogIn => users
            .get(&state.demo_user_id)
            .cloned()
            .ok_or(ApiError::NotFound)?,
        SessionKind::SignUp => {
            let user = User::new(Uuid::now_v7());
            users.insert(user.id, user.clone());
            user
        }
    };
    let token = dev_token(user.id);
    Ok(HttpResponse::Created().json(json!({
        "access_token": token,
        "refresh_token": token,
        "user": UserView::from(&user),
    })))
}
