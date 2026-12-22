use actix_web::{App, http::StatusCode, middleware, test, web};
use api::{app, middleware::request_id, state::AppState};
use serde_json::{Value, json};

macro_rules! service {
    () => {
        test::init_service(
            App::new()
                .app_data(web::Data::new(AppState::seeded()))
                .app_data(app::json_config())
                .wrap(middleware::from_fn(request_id))
                .configure(app::configure),
        )
        .await
    };
}

macro_rules! session {
    ($svc:expr, $kind:expr) => {{
        let phone = if $kind == "log_in" {
            api::state::DEMO_PHONE.to_owned()
        } else {
            format!("+23480{:08}", uuid::Uuid::new_v4().as_u128() % 100_000_000)
        };
        let sent: Value = test::read_body_json(
            test::call_service(
                &$svc,
                test::TestRequest::post()
                    .uri("/auth/v1/otp/send")
                    .set_json(json!({ "phone": phone, "purpose": $kind }))
                    .to_request(),
            )
            .await,
        )
        .await;
        let res: Value = test::call_and_read_body_json(
            &$svc,
            test::TestRequest::post()
                .uri("/auth/v1/otp/verify")
                .set_json(json!({ "challenge_id": sent["challenge_id"], "code": sent["dev_code"] }))
                .to_request(),
        )
        .await;
        format!("Bearer {}", res["access_token"].as_str().unwrap())
    }};
}

macro_rules! step {
    ($svc:expr, $token:expr, $action:expr, $step:expr) => {
        test::call_service(
            &$svc,
            test::TestRequest::post()
                .uri(&format!("/ums/v1/me/onboarding/{}", $action))
                .insert_header(("Authorization", $token.as_str()))
                .set_json(json!({ "step": $step }))
                .to_request(),
        )
        .await
    };
}

#[actix_web::test]
async fn me_needs_a_token() {
    let svc = service!();
    let res = test::call_service(
        &svc,
        test::TestRequest::get().uri("/ums/v1/me").to_request(),
    )
    .await;
    assert_eq!(res.status(), StatusCode::UNAUTHORIZED);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "unauthorized");
}

#[actix_web::test]
async fn existing_user_has_finished_onboarding() {
    let svc = service!();
    let token = session!(svc, "log_in");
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
async fn new_user_walks_onboarding_to_done() {
    let svc = service!();
    let token = session!(svc, "sign_up");

    for (action, step) in [
        ("skip", "biometrics"),
        ("complete", "kast_tag"),
        ("skip", "contacts"),
        ("complete", "terms"),
        ("complete", "kyc"),
    ] {
        let res = step!(svc, token, action, step);
        assert_eq!(res.status(), StatusCode::OK, "{action} {step}");
    }
    let res = step!(svc, token, "complete", "kyc_review");
    let me: Value = test::read_body_json(res).await;
    assert_eq!(me["onboarding_step"], "done");
}

#[actix_web::test]
async fn out_of_order_and_unskippable_steps_conflict() {
    let svc = service!();
    let token = session!(svc, "sign_up");

    let res = step!(svc, token, "complete", "terms");
    assert_eq!(res.status(), StatusCode::CONFLICT);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "onboarding_out_of_order");

    for s in ["biometrics", "kast_tag", "contacts"] {
        step!(svc, token, "skip", s);
    }
    let res = step!(svc, token, "skip", "terms");
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "onboarding_not_skippable");
}
