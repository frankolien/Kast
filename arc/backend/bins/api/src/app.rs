use crate::{error::ApiError, routes};
use actix_web::{HttpResponse, error::JsonPayloadError, web};

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.configure(routes::health::configure)
        .service(web::scope("/wms/v1").configure(routes::wms::configure))
        .service(web::scope("/cms/v1").configure(routes::cms::configure))
        .service(routes::stubs::scope("/auth/v1", "Season 3").configure(routes::auth::configure))
        .service(routes::stubs::scope("/ums/v1", "Season 3").configure(routes::ums::configure))
        .service(routes::stubs::scope("/rms/v1", "Season 6"))
        .service(routes::stubs::scope("/notification/v1", "Season 2"))
        .service(routes::stubs::scope("/bms/v1", "the bonus season"))
        .service(routes::stubs::scope("/cai", "the bonus season"))
        .default_service(web::to(|| async {
            Err::<HttpResponse, _>(ApiError::NotFound)
        }));
}

pub fn json_config() -> web::JsonConfig {
    web::JsonConfig::default()
        .limit(64 * 1024)
        .error_handler(|err: JsonPayloadError, _req| ApiError::BadJson(err.to_string()).into())
}
