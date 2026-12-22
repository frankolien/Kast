#![allow(dead_code)]

use actix_http::Request;
use actix_web::{
    Error,
    body::MessageBody,
    dev::{Service, ServiceResponse},
    test,
};
use serde_json::{Value, json};

#[macro_export]
macro_rules! service {
    () => {
        actix_web::test::init_service(
            actix_web::App::new()
                .app_data(actix_web::web::Data::new(api::state::AppState::seeded()))
                .app_data(api::app::json_config())
                .wrap(actix_web::middleware::from_fn(api::middleware::request_id))
                .configure(api::app::configure),
        )
        .await
    };
}

pub async fn post<S, B>(svc: &S, uri: &str, body: Value) -> ServiceResponse<B>
where
    S: Service<Request, Response = ServiceResponse<B>, Error = Error>,
    B: MessageBody,
{
    test::call_service(
        svc,
        test::TestRequest::post()
            .uri(uri)
            .set_json(body)
            .to_request(),
    )
    .await
}

pub async fn send_code<S, B>(svc: &S, phone: &str, purpose: &str) -> ServiceResponse<B>
where
    S: Service<Request, Response = ServiceResponse<B>, Error = Error>,
    B: MessageBody,
{
    post(
        svc,
        "/auth/v1/otp/send",
        json!({ "phone": phone, "purpose": purpose }),
    )
    .await
}

pub async fn sign_in<S, B>(svc: &S, phone: &str, purpose: &str) -> String
where
    S: Service<Request, Response = ServiceResponse<B>, Error = Error>,
    B: MessageBody,
{
    let sent: Value = test::read_body_json(send_code(svc, phone, purpose).await).await;
    let res = post(
        svc,
        "/auth/v1/otp/verify",
        json!({ "challenge_id": sent["challenge_id"], "code": sent["dev_code"] }),
    )
    .await;
    let body: Value = test::read_body_json(res).await;
    format!("Bearer {}", body["access_token"].as_str().unwrap())
}
