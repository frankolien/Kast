use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, Hash, Serialize, Deserialize)]
#[serde(try_from = "String", into = "String")]
pub struct Phone(String);

#[derive(Debug, thiserror::Error, PartialEq, Eq)]
#[error("enter a valid mobile number")]
pub struct InvalidPhone;

impl Phone {
    pub fn parse(raw: &str) -> Result<Self, InvalidPhone> {
        let rest = raw.trim().strip_prefix('+').ok_or(InvalidPhone)?;
        let digits: String = rest
            .chars()
            .filter(|c| !matches!(c, ' ' | '-' | '(' | ')'))
            .collect();
        let valid = (8..=15).contains(&digits.len())
            && digits.chars().all(|c| c.is_ascii_digit())
            && !digits.starts_with('0');
        if valid {
            Ok(Self(format!("+{digits}")))
        } else {
            Err(InvalidPhone)
        }
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }

    pub fn masked(&self) -> String {
        let last4 = &self.0[self.0.len() - 4..];
        format!("•••• {last4}")
    }
}

impl TryFrom<String> for Phone {
    type Error = InvalidPhone;

    fn try_from(value: String) -> Result<Self, Self::Error> {
        Self::parse(&value)
    }
}

impl From<Phone> for String {
    fn from(phone: Phone) -> Self {
        phone.0
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn normalizes_spaces_and_dashes() {
        assert_eq!(
            Phone::parse(" +234 801-234 5678 ").unwrap().as_str(),
            "+2348012345678"
        );
    }

    #[test]
    fn rejects_missing_plus_short_long_letters_and_trunk_zero() {
        for bad in [
            "2348012345678",
            "+1234",
            "+1234567890123456",
            "+23480abc5678",
            "+0801234567",
        ] {
            assert_eq!(Phone::parse(bad), Err(InvalidPhone), "{bad}");
        }
    }

    #[test]
    fn masks_all_but_the_last_four_digits() {
        assert_eq!(
            Phone::parse("+2348012345678").unwrap().masked(),
            "•••• 5678"
        );
    }
}
