use crate::phone::Phone;
use serde::{Deserialize, Serialize};
use uuid::Uuid;

pub const CODE_LEN: usize = 6;
pub const CODE_TTL_SECS: i64 = 5 * 60;
pub const RESEND_AFTER_SECS: i64 = 30;
pub const MAX_ATTEMPTS: u8 = 5;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum OtpPurpose {
    SignUp,
    LogIn,
}

#[derive(Debug, thiserror::Error, PartialEq, Eq)]
pub enum OtpError {
    #[error("that code isn't right")]
    WrongCode { attempts_left: u8 },
    #[error("too many wrong codes, request a new one")]
    TooManyAttempts,
    #[error("this code has expired, request a new one")]
    Expired,
    #[error("this code was already used")]
    AlreadyUsed,
}

#[derive(Debug, Clone)]
pub struct OtpChallenge {
    pub id: Uuid,
    pub phone: Phone,
    pub purpose: OtpPurpose,
    code: String,
    issued_at: i64,
    attempts: u8,
    used: bool,
}

impl OtpChallenge {
    pub fn issue(id: Uuid, phone: Phone, purpose: OtpPurpose, code: String, now: i64) -> Self {
        debug_assert_eq!(code.len(), CODE_LEN);
        Self {
            id,
            phone,
            purpose,
            code,
            issued_at: now,
            attempts: 0,
            used: false,
        }
    }

    pub fn code(&self) -> &str {
        &self.code
    }

    pub fn expires_at(&self) -> i64 {
        self.issued_at + CODE_TTL_SECS
    }

    pub fn resend_at(&self) -> i64 {
        self.issued_at + RESEND_AFTER_SECS
    }

    pub fn is_live(&self, now: i64) -> bool {
        !self.used && now < self.expires_at() && self.attempts < MAX_ATTEMPTS
    }

    pub fn verify(&mut self, attempt: &str, now: i64) -> Result<(), OtpError> {
        if self.used {
            return Err(OtpError::AlreadyUsed);
        }
        if now >= self.expires_at() {
            return Err(OtpError::Expired);
        }
        if self.attempts >= MAX_ATTEMPTS {
            return Err(OtpError::TooManyAttempts);
        }
        if constant_time_eq(attempt.as_bytes(), self.code.as_bytes()) {
            self.used = true;
            return Ok(());
        }
        self.attempts += 1;
        match MAX_ATTEMPTS - self.attempts {
            0 => Err(OtpError::TooManyAttempts),
            left => Err(OtpError::WrongCode {
                attempts_left: left,
            }),
        }
    }
}

fn constant_time_eq(a: &[u8], b: &[u8]) -> bool {
    a.len() == b.len() && a.iter().zip(b).fold(0u8, |acc, (x, y)| acc | (x ^ y)) == 0
}

#[cfg(test)]
mod tests {
    use super::*;

    fn challenge() -> OtpChallenge {
        OtpChallenge::issue(
            Uuid::nil(),
            Phone::parse("+2348012345678").unwrap(),
            OtpPurpose::SignUp,
            "123456".into(),
            1_000,
        )
    }

    #[test]
    fn right_code_works_once() {
        let mut c = challenge();
        assert_eq!(c.verify("123456", 1_010), Ok(()));
        assert_eq!(c.verify("123456", 1_011), Err(OtpError::AlreadyUsed));
    }

    #[test]
    fn wrong_codes_count_down_then_lock() {
        let mut c = challenge();
        for left in (1..MAX_ATTEMPTS).rev() {
            assert_eq!(
                c.verify("000000", 1_010),
                Err(OtpError::WrongCode {
                    attempts_left: left
                })
            );
        }
        assert_eq!(c.verify("000000", 1_010), Err(OtpError::TooManyAttempts));
        assert_eq!(c.verify("123456", 1_010), Err(OtpError::TooManyAttempts));
    }

    #[test]
    fn expires_after_five_minutes() {
        let mut c = challenge();
        assert_eq!(
            c.verify("123456", 1_000 + CODE_TTL_SECS),
            Err(OtpError::Expired)
        );
    }

    #[test]
    fn resend_waits_thirty_seconds() {
        assert_eq!(challenge().resend_at(), 1_030);
    }
}
