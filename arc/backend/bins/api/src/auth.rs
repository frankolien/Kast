use crate::{error::ApiError, state::AppState};
use actix_web::{FromRequest, HttpRequest, dev::Payload, http::header, web};
use std::future::{Ready, ready};
use uuid::Uuid;

const DEV_TOKEN_PREFIX: &str = "dev.";

pub fn dev_token(user_id: Uuid) -> String {
    format!("{DEV_TOKEN_PREFIX}{user_id}")
}

pub struct CurrentUser(pub Uuid);

impl FromRequest for CurrentUser {
    type Error = ApiError;
    type Future = Ready<Result<Self, ApiError>>;

    fn from_request(req: &HttpRequest, _: &mut Payload) -> Self::Future {
        ready(authenticate(req))
    }
}

fn authenticate(req: &HttpRequest) -> Result<CurrentUser, ApiError> {
    let id = req
        .headers()
        .get(header::AUTHORIZATION)
        .and_then(|v| v.to_str().ok())
        .and_then(|v| v.strip_prefix("Bearer "))
        .and_then(|t| t.strip_prefix(DEV_TOKEN_PREFIX))
        .and_then(|id| Uuid::parse_str(id).ok())
        .ok_or(ApiError::Unauthorized)?;

    let state = req
        .app_data::<web::Data<AppState>>()
        .ok_or_else(|| anyhow::anyhow!("AppState missing"))?;
    let users = state
        .users
        .read()
        .map_err(|_| anyhow::anyhow!("users lock poisoned"))?;
    if users.contains_key(&id) {
        Ok(CurrentUser(id))
    } else {
        Err(ApiError::Unauthorized)
    }
}
