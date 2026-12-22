use serde::Deserialize;

#[derive(Debug, Clone, Deserialize)]
pub struct Settings {
    pub env: String,
    pub http: Http,
    #[serde(default)]
    pub auth: Auth,
    pub telemetry: Telemetry,
}

#[derive(Debug, Clone, Deserialize)]
pub struct Http {
    pub host: String,
    pub port: u16,
}

#[derive(Debug, Clone, Default, Deserialize)]
pub struct Auth {
    #[serde(default)]
    pub echo_codes: bool,
}

#[derive(Debug, Clone, Deserialize)]
pub struct Telemetry {
    pub format: String,
    pub filter: String,
}

impl Settings {
    pub fn load_from(dir: &str) -> anyhow::Result<Self> {
        let _ = dotenvy::dotenv();
        let env = std::env::var("KAST_ENV").unwrap_or_else(|_| "dev".into());

        let settings = config::Config::builder()
            .set_default("env", env.clone())?
            .add_source(config::File::with_name(&format!("{dir}/default")))
            .add_source(config::File::with_name(&format!("{dir}/{env}")).required(false))
            .add_source(
                config::Environment::with_prefix("KAST")
                    .prefix_separator("__")
                    .separator("__"),
            )
            .build()?;
        Ok(settings.try_deserialize()?)
    }
}
