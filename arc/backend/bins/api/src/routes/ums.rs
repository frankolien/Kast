use crate::{auth::CurrentUser, error::ApiError, state::AppState};
use actix_web::{HttpResponse, get, post, web};
use domain::{OnboardingError, OnboardingStep, User};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.service(me).service(complete_step).service(skip_step);
}

#[derive(Serialize)]
pub struct UserView {
    id: Uuid,
    first_name: Option<String>,
    kast_tag: Option<String>,
    onboarding_step: OnboardingStep,
}

impl From<&User> for UserView {
    fn from(u: &User) -> Self {
        Self {
            id: u.id,
            first_name: u.first_name.clone(),
            kast_tag: u.kast_tag.clone(),
            onboarding_step: u.onboarding.step,
        }
    }
}

#[derive(Deserialize)]
struct StepBody {
    step: OnboardingStep,
}

#[get("/me")]
async fn me(state: web::Data<AppState>, user: CurrentUser) -> Result<HttpResponse, ApiError> {
    with_user(&state, user.0, |_| Ok(()))
}

#[post("/me/onboarding/complete")]
async fn complete_step(
    state: web::Data<AppState>,
    user: CurrentUser,
    body: web::Json<StepBody>,
) -> Result<HttpResponse, ApiError> {
    with_user(&state, user.0, |u| {
        u.onboarding.complete(body.step).map(|_| ())
    })
}

#[post("/me/onboarding/skip")]
async fn skip_step(
    state: web::Data<AppState>,
    user: CurrentUser,
    body: web::Json<StepBody>,
) -> Result<HttpResponse, ApiError> {
    with_user(&state, user.0, |u| u.onboarding.skip(body.step).map(|_| ()))
}

fn with_user(
    state: &AppState,
    id: Uuid,
    change: impl FnOnce(&mut User) -> Result<(), OnboardingError>,
) -> Result<HttpResponse, ApiError> {
    let mut users = state
        .users
        .write()
        .map_err(|_| anyhow::anyhow!("users lock poisoned"))?;
    let user = users.get_mut(&id).ok_or(ApiError::Unauthorized)?;
    change(user)?;
    Ok(HttpResponse::Ok().json(UserView::from(&*user)))
}
