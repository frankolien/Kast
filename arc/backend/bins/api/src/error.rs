use actix_web::{HttpResponse, ResponseError, http::StatusCode};
use serde::Serialize;
use serde_json::{Value, json};

#[derive(Debug, thiserror::Error)]
pub enum ApiError {
    #[error("invalid JSON: {0}")]
    BadJson(String),
    #[error("{message}")]
    Validation {
        field: &'static str,
        message: String,
    },
    #[error("sign in to continue")]
    Unauthorized,
    #[error("not found")]
    NotFound,
    #[error("{message}")]
    Conflict { code: &'static str, message: String },
    #[error("{message}")]
    Rule {
        status: StatusCode,
        code: &'static str,
        message: String,
        details: Option<Value>,
    },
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
    fields: Option<Value>,
    details: Option<Value>,
}

impl ApiError {
    fn code(&self) -> &'static str {
        match self {
            ApiError::BadJson(_) | ApiError::Validation { .. } => "validation_failed",
            ApiError::Unauthorized => "unauthorized",
            ApiError::NotFound => "not_found",
            ApiError::Conflict { code, .. } | ApiError::Rule { code, .. } => code,
            ApiError::NotImplemented(_) => "not_implemented",
            ApiError::Internal(_) => "internal",
        }
    }
}

impl ResponseError for ApiError {
    fn status_code(&self) -> StatusCode {
        match self {
            ApiError::BadJson(_) | ApiError::Validation { .. } => StatusCode::BAD_REQUEST,
            ApiError::Unauthorized => StatusCode::UNAUTHORIZED,
            ApiError::NotFound => StatusCode::NOT_FOUND,
            ApiError::Conflict { .. } => StatusCode::CONFLICT,
            ApiError::Rule { status, .. } => *status,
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
        let fields = match self {
            ApiError::Validation { field, message } => Some(json!({ *field: [message] })),
            _ => None,
        };
        let details = match self {
            ApiError::Rule { details, .. } => details.clone(),
            _ => None,
        };
        HttpResponse::build(self.status_code()).json(Body {
            error: ErrorBody {
                code: self.code(),
                message,
                fields,
                details,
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

impl From<domain::OtpError> for ApiError {
    fn from(err: domain::OtpError) -> Self {
        let (status, code, details) = match err {
            domain::OtpError::WrongCode { attempts_left } => (
                StatusCode::BAD_REQUEST,
                "otp_invalid",
                Some(json!({ "attempts_left": attempts_left })),
            ),
            domain::OtpError::TooManyAttempts => {
                (StatusCode::TOO_MANY_REQUESTS, "otp_locked", None)
            }
            domain::OtpError::Expired => (StatusCode::GONE, "otp_expired", None),
            domain::OtpError::AlreadyUsed => (StatusCode::GONE, "otp_used", None),
        };
        ApiError::Rule {
            status,
            code,
            message: err.to_string(),
            details,
        }
    }
}

impl From<domain::InvalidPhone> for ApiError {
    fn from(err: domain::InvalidPhone) -> Self {
        ApiError::Validation {
            field: "phone",
            message: err.to_string(),
        }
    }
}
