use actix_web::{HttpResponse, ResponseError, http::StatusCode};
use serde::Serialize;

#[derive(Debug, thiserror::Error)]
pub enum ApiError {
    #[error("invalid JSON: {0}")]
    BadJson(String),
    #[error("sign in to continue")]
    Unauthorized,
    #[error("not found")]
    NotFound,
    #[error("{message}")]
    Conflict { code: &'static str, message: String },
    #[error("not built yet; arrives in {0}")]
    NotImplemented(&'static str),
    #[error(transparent)]
    Internal(#[from] anyhow::Error),
}

#[derive(Serialize)]
struct Body<'a> {
    error: ErrorBody<'a>,
}

#[derive(Serialize)]
struct ErrorBody<'a> {
    code: &'a str,
    message: String,
    fields: Option<serde_json::Value>,
    details: Option<serde_json::Value>,
}

impl ApiError {
    fn code(&self) -> &'static str {
        match self {
            ApiError::BadJson(_) => "validation_failed",
            ApiError::Unauthorized => "unauthorized",
            ApiError::NotFound => "not_found",
            ApiError::Conflict { code, .. } => code,
            ApiError::NotImplemented(_) => "not_implemented",
            ApiError::Internal(_) => "internal",
        }
    }
}

impl ResponseError for ApiError {
    fn status_code(&self) -> StatusCode {
        match self {
            ApiError::BadJson(_) => StatusCode::BAD_REQUEST,
            ApiError::Unauthorized => StatusCode::UNAUTHORIZED,
            ApiError::NotFound => StatusCode::NOT_FOUND,
            ApiError::Conflict { .. } => StatusCode::CONFLICT,
            ApiError::NotImplemented(_) => StatusCode::NOT_IMPLEMENTED,
            ApiError::Internal(_) => StatusCode::INTERNAL_SERVER_ERROR,
        }
    }

    fn error_response(&self) -> HttpResponse {
        let message = match self {
            ApiError::Internal(err) => {
                tracing::error!(error = ?err, "internal error");
                "Something went wrong on our side.".to_owned()
            }
            other => other.to_string(),
        };
        HttpResponse::build(self.status_code()).json(Body {
            error: ErrorBody {
                code: self.code(),
                message,
                fields: None,
                details: None,
            },
        })
    }
}

impl From<domain::OnboardingError> for ApiError {
    fn from(err: domain::OnboardingError) -> Self {
        let code = match err {
            domain::OnboardingError::AlreadyDone => "onboarding_done",
            domain::OnboardingError::OutOfOrder { .. } => "onboarding_out_of_order",
            domain::OnboardingError::NotSkippable(_) => "onboarding_not_skippable",
        };
        ApiError::Conflict {
            code,
            message: err.to_string(),
        }
    }
}
