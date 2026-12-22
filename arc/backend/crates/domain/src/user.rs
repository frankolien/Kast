use crate::onboarding::Onboarding;
use serde::{Deserialize, Serialize};
use uuid::Uuid;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct User {
    pub id: Uuid,
    pub first_name: Option<String>,
    pub kast_tag: Option<String>,
    pub onboarding: Onboarding,
}

impl User {
    pub fn new(id: Uuid) -> Self {
        Self {
            id,
            first_name: None,
            kast_tag: None,
            onboarding: Onboarding::new(),
        }
    }
}
