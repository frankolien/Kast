use crate::{onboarding::Onboarding, phone::Phone};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct User {
    pub id: Uuid,
    pub phone: Phone,
    pub first_name: Option<String>,
    pub kast_tag: Option<String>,
    pub onboarding: Onboarding,
}

impl User {
    pub fn new(id: Uuid, phone: Phone) -> Self {
        Self {
            id,
            phone,
            first_name: None,
            kast_tag: None,
            onboarding: Onboarding::new(),
        }
    }
}
