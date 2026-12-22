use domain::{Card, CardKind, CardStatus, Money, Onboarding, OtpChallenge, Phone, User};
use serde::Serialize;
use std::{collections::HashMap, sync::RwLock};
use uuid::Uuid;

pub const DEMO_PHONE: &str = "+15555550100";

pub struct AppState {
    pub echo_codes: bool,
    pub users: RwLock<HashMap<Uuid, User>>,
    pub challenges: RwLock<HashMap<Uuid, OtpChallenge>>,
    pub sessions: RwLock<HashMap<String, Uuid>>,
    pub accounts: Vec<AccountView>,
    pub cards: RwLock<HashMap<Uuid, Card>>,
}

#[derive(Debug, Clone, Serialize)]
pub struct AccountView {
    pub id: Uuid,
    #[serde(rename = "type")]
    pub kind: &'static str,
    pub asset: &'static str,
    pub available: i64,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub pending: Option<i64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub apy_bps: Option<u32>,
}

impl AppState {
    pub fn seeded() -> Self {
        let spend = Money::usd(1_250_000_000);
        let reserve = Money::usd(500_000_000);

        let accounts = vec![
            AccountView {
                id: Uuid::now_v7(),
                kind: "spend",
                asset: spend.asset.code(),
                available: spend.amount,
                pending: Some(12_400_000),
                apy_bps: None,
            },
            AccountView {
                id: Uuid::now_v7(),
                kind: "reserve",
                asset: reserve.asset.code(),
                available: reserve.amount,
                pending: None,
                apy_bps: Some(800),
            },
        ];

        let card = |kind, status, last4: &str, label: &str, expiry: &str| Card {
            id: Uuid::now_v7(),
            kind,
            status,
            last4: last4.into(),
            label: label.into(),
            network: "visa".into(),
            expiry: expiry.into(),
        };
        let cards = [
            card(
                CardKind::Virtual,
                CardStatus::Active,
                "4821",
                "Everyday",
                "11/29",
            ),
            card(
                CardKind::Virtual,
                CardStatus::Frozen,
                "9034",
                "Subscriptions",
                "03/30",
            ),
            card(
                CardKind::Physical,
                CardStatus::Active,
                "1177",
                "Travel",
                "08/30",
            ),
        ];

        let demo = User {
            first_name: Some("Frank".into()),
            kast_tag: Some("frankolien".into()),
            onboarding: Onboarding::finished(),
            ..User::new(
                Uuid::now_v7(),
                Phone::parse(DEMO_PHONE).expect("demo phone is valid"),
            )
        };

        Self {
            echo_codes: true,
            users: RwLock::new(HashMap::from([(demo.id, demo)])),
            challenges: RwLock::new(HashMap::new()),
            sessions: RwLock::new(HashMap::new()),
            accounts,
            cards: RwLock::new(cards.into_iter().map(|c| (c.id, c)).collect()),
        }
    }
}
