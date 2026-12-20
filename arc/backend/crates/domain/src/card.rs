use serde::{Deserialize, Serialize};
use uuid::Uuid;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum CardKind {
    Virtual,
    Physical,
    SingleUse,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum CardStatus {
    Active,
    Frozen,
    Cancelled,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Card {
    pub id: Uuid,
    pub kind: CardKind,
    pub status: CardStatus,
    pub last4: String,
    pub label: String,
    pub network: String,
    pub expiry: String,
}

#[derive(Debug, thiserror::Error, PartialEq, Eq)]
pub enum CardRuleError {
    #[error("card is cancelled")]
    Cancelled,
}

impl Card {
    pub fn freeze(&mut self) -> Result<(), CardRuleError> {
        match self.status {
            CardStatus::Cancelled => Err(CardRuleError::Cancelled),
            _ => {
                self.status = CardStatus::Frozen;
                Ok(())
            }
        }
    }

    pub fn unfreeze(&mut self) -> Result<(), CardRuleError> {
        match self.status {
            CardStatus::Cancelled => Err(CardRuleError::Cancelled),
            _ => {
                self.status = CardStatus::Active;
                Ok(())
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn card(status: CardStatus) -> Card {
        Card {
            id: Uuid::now_v7(),
            kind: CardKind::Virtual,
            status,
            last4: "4821".into(),
            label: "Everyday".into(),
            network: "visa".into(),
            expiry: "11/29".into(),
        }
    }

    #[test]
    fn freeze_and_unfreeze_are_idempotent() {
        let mut c = card(CardStatus::Active);
        c.freeze().unwrap();
        c.freeze().unwrap();
        assert_eq!(c.status, CardStatus::Frozen);
        c.unfreeze().unwrap();
        assert_eq!(c.status, CardStatus::Active);
    }

    #[test]
    fn cancelled_cards_cannot_change() {
        let mut c = card(CardStatus::Cancelled);
        assert_eq!(c.freeze(), Err(CardRuleError::Cancelled));
        assert_eq!(c.unfreeze(), Err(CardRuleError::Cancelled));
    }
}
