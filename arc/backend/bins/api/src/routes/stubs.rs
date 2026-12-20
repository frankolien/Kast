use crate::error::ApiError;
use actix_web::{HttpResponse, Scope, web};

pub fn scope(path: &'static str, season: &'static str) -> Scope {
    web::scope(path).default_service(web::to(move || async move {
        Err::<HttpResponse, _>(ApiError::NotImplemented(season))
    }))
}
