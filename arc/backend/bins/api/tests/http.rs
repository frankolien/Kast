use actix_web::{App, http::StatusCode, middleware, test, web};
use api::{app, middleware::request_id, state::AppState};
use serde_json::Value;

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

#[actix_web::test]
async fn health_is_ok() {
    let svc = service!();
    let res: Value =
        test::call_and_read_body_json(&svc, test::TestRequest::get().uri("/health").to_request())
            .await;
    assert_eq!(res["status"], "ok");
}

#[actix_web::test]
async fn echoes_the_client_request_id() {
    let svc = service!();
    let req = test::TestRequest::get()
        .uri("/health")
        .insert_header(("X-Request-Id", "abc-123"))
        .to_request();
    let res = test::call_service(&svc, req).await;
    assert_eq!(res.headers().get("x-request-id").unwrap(), "abc-123");
}

#[actix_web::test]
async fn lists_accounts_in_minor_units() {
    let svc = service!();
    let res: Value = test::call_and_read_body_json(
        &svc,
        test::TestRequest::get()
            .uri("/wms/v1/accounts")
            .to_request(),
    )
    .await;
    let spend = &res["data"][0];
    assert_eq!(spend["type"], "spend");
    assert_eq!(spend["available"], 1_250_000_000_i64);
    assert_eq!(res["data"][1]["apy_bps"], 800);
}

#[actix_web::test]
async fn freeze_then_unfreeze_a_card() {
    let svc = service!();
    let list: Value = test::call_and_read_body_json(
        &svc,
        test::TestRequest::get().uri("/cms/v1/cards").to_request(),
    )
    .await;
    let active = list["data"]
        .as_array()
        .unwrap()
        .iter()
        .find(|c| c["status"] == "active")
        .unwrap();
    let id = active["id"].as_str().unwrap();

    let frozen: Value = test::call_and_read_body_json(
        &svc,
        test::TestRequest::post()
            .uri(&format!("/cms/v1/cards/{id}/freeze"))
            .to_request(),
    )
    .await;
    assert_eq!(frozen["status"], "frozen");

    let again = test::call_service(
        &svc,
        test::TestRequest::post()
            .uri(&format!("/cms/v1/cards/{id}/freeze"))
            .to_request(),
    )
    .await;
    assert_eq!(again.status(), StatusCode::OK);

    let active: Value = test::call_and_read_body_json(
        &svc,
        test::TestRequest::post()
            .uri(&format!("/cms/v1/cards/{id}/unfreeze"))
            .to_request(),
    )
    .await;
    assert_eq!(active["status"], "active");
}

#[actix_web::test]
async fn unknown_card_is_404_in_the_error_shape() {
    let svc = service!();
    let req = test::TestRequest::post()
        .uri("/cms/v1/cards/0193a0a0-0000-7000-8000-000000000000/freeze")
        .to_request();
    let res = test::call_service(&svc, req).await;
    assert_eq!(res.status(), StatusCode::NOT_FOUND);
    let body: Value = test::read_body_json(res).await;
    assert_eq!(body["error"]["code"], "not_found");
}

#[actix_web::test]
async fn unbuilt_scopes_answer_501() {
    let svc = service!();
    for uri in [
        "/auth/v1/login/start",
        "/bms/v1/businesses",
        "/cai/invocations",
    ] {
        let res = test::call_service(&svc, test::TestRequest::post().uri(uri).to_request()).await;
        assert_eq!(res.status(), StatusCode::NOT_IMPLEMENTED, "{uri}");
        let body: Value = test::read_body_json(res).await;
        assert_eq!(body["error"]["code"], "not_implemented");
    }
}
