use actix_web::{App, HttpServer, middleware, web};
use api::{app, middleware::request_id, state::AppState};
use platform::Settings;

#[actix_web::main]
async fn main() -> anyhow::Result<()> {
    let settings = Settings::load_from(concat!(env!("CARGO_MANIFEST_DIR"), "/../../config"))?;
    platform::telemetry::init(&settings.telemetry);

    let state = web::Data::new(AppState {
        echo_codes: settings.auth.echo_codes,
        ..AppState::seeded()
    });

    let addr = (settings.http.host.clone(), settings.http.port);
    tracing::info!(env = %settings.env, host = %addr.0, port = addr.1, "Kast api listening");

    HttpServer::new(move || {
        App::new()
            .app_data(state.clone())
            .app_data(app::json_config())
            .wrap(middleware::from_fn(request_id))
            .configure(app::configure)
    })
    .bind(addr)?
    .run()
    .await?;
    Ok(())
}
