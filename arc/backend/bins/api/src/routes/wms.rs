use crate::state::AppState;
use actix_web::{HttpResponse, get, web};
use serde_json::json;

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.service(accounts);
}

#[get("/accounts")]
async fn accounts(state: web::Data<AppState>) -> HttpResponse {
    HttpResponse::Ok().json(json!({ "data": state.accounts }))
}
