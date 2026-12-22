mod common;

use actix_web::{http::StatusCode, test};
use api::state::DEMO_PHONE;
use common::{post, send_code, sign_in};
use serde_json::{Value, json};

const NEW_PHONE: &str = "+2348012345678";

#[actix_web::test]
async fn sign_up_sends_a_code_then_verifying_it_creates_the_user() {
    let svc = service!();
    let res = send_code(&svc, "+234 801 234 5678", "sign_up").await;
    assert_eq!(res.status(), StatusCode::CREATED);
    let sent: Value = test::read_body_json(res).await;
    assert_eq!(sent["phone_masked"], "•••• 5678");
    assert_eq!(sent["resend_in"], 30);
    assert_eq!(sent["dev_code"].as_str().unwrap().len(), 6);

    let res = post(
        &svc,
        "/auth/v1/otp/verify",
        json!({ "challenge_id": sent["challenge_id"], "code": sent["dev_code"] }),
    )
    .await;
    assert_eq!(res.status(), StatusCode::OK);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["user"]["onboarding_step"], "biometrics");
    assert_eq!(body["access_token"].as_str().unwrap().len(), 64);
}

#[actix_web::test]
async fn log_in_finds_the_existing_user() {
    let svc = service!();
    let token = sign_in(&svc, DEMO_PHONE, "log_in").await;
    let me: Value = test::call_and_read_body_json(
        &svc,
        test::TestRequest::get()
            .uri("/ums/v1/me")
            .insert_header(("Authorization", token.as_str()))
            .to_request(),
    )
    .await;
    assert_eq!(me["onboarding_step"], "done");
}

#[actix_web::test]
async fn sign_up_with_a_taken_number_and_log_in_with_an_unknown_one_fail() {
    let svc = service!();
    let res = send_code(&svc, DEMO_PHONE, "sign_up").await;
    assert_eq!(res.status(), StatusCode::CONFLICT);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "phone_taken");

    let res = send_code(&svc, NEW_PHONE, "log_in").await;
    assert_eq!(res.status(), StatusCode::NOT_FOUND);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "phone_not_registered");
}

#[actix_web::test]
async fn bad_phone_is_a_field_error() {
    let svc = service!();
    let res = send_code(&svc, "08012345678", "sign_up").await;
    assert_eq!(res.status(), StatusCode::BAD_REQUEST);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "validation_failed");
    assert!(body["error"]["fields"]["phone"].is_array());
}

#[actix_web::test]
async fn resending_too_soon_is_rate_limited() {
    let svc = service!();
    send_code(&svc, NEW_PHONE, "sign_up").await;
    let res = send_code(&svc, NEW_PHONE, "sign_up").await;
    assert_eq!(res.status(), StatusCode::TOO_MANY_REQUESTS);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "otp_resend_too_soon");
    assert!(body["error"]["details"]["retry_after"].as_i64().unwrap() > 0);
}

#[actix_web::test]
async fn wrong_code_says_how_many_tries_are_left_and_a_used_code_is_gone() {
    let svc = service!();
    let sent: Value = test::read_body_json(send_code(&svc, NEW_PHONE, "sign_up").await).await;
    let id = &sent["challenge_id"];

    let res = post(
        &svc,
        "/auth/v1/otp/verify",
        json!({ "challenge_id": id, "code": "999999x" }),
    )
    .await;
    assert_eq!(res.status(), StatusCode::BAD_REQUEST);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "otp_invalid");
    assert_eq!(body["error"]["details"]["attempts_left"], 4);

    let ok = post(
        &svc,
        "/auth/v1/otp/verify",
        json!({ "challenge_id": id, "code": sent["dev_code"] }),
    )
    .await;
    assert_eq!(ok.status(), StatusCode::OK);
    let again = post(
        &svc,
        "/auth/v1/otp/verify",
        json!({ "challenge_id": id, "code": sent["dev_code"] }),
    )
    .await;
    assert_eq!(again.status(), StatusCode::GONE);
}

#[actix_web::test]
async fn a_made_up_token_is_unauthorized() {
    let svc = service!();
    let res = test::call_service(
        &svc,
        test::TestRequest::get()
            .uri("/ums/v1/me")
            .insert_header((
                "Authorization",
                "Bearer dev.0193a0a0-0000-7000-8000-000000000000",
            ))
            .to_request(),
    )
    .await;
    assert_eq!(res.status(), StatusCode::UNAUTHORIZED);
}
