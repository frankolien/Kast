use serde::{Deserialize, Serialize};
use std::fmt;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize)]
#[serde(rename_all = "UPPERCASE")]
pub enum Asset {
    Usd,
    Usdc,
    Usdt,
}

impl Asset {
    pub const fn decimals(self) -> u32 {
        match self {
            Asset::Usd | Asset::Usdc | Asset::Usdt => 6,
        }
    }

    pub const fn code(self) -> &'static str {
        match self {
            Asset::Usd => "USD",
            Asset::Usdc => "USDC",
            Asset::Usdt => "USDT",
        }
    }
}

#[derive(Debug, thiserror::Error, PartialEq, Eq)]
pub enum MoneyError {
    #[error("cannot combine {0:?} with {1:?}")]
    AssetMismatch(Asset, Asset),
    #[error("amount overflow")]
    Overflow,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize)]
pub struct Money {
    pub amount: i64,
    pub asset: Asset,
}

impl Money {
    pub const fn new(amount: i64, asset: Asset) -> Self {
        Self { amount, asset }
    }

    pub const fn usd(micros: i64) -> Self {
        Self::new(micros, Asset::Usd)
    }

    pub const fn zero(asset: Asset) -> Self {
        Self::new(0, asset)
    }

    pub fn checked_add(self, other: Money) -> Result<Money, MoneyError> {
        self.same_asset(other)?;
        let amount = self
            .amount
            .checked_add(other.amount)
            .ok_or(MoneyError::Overflow)?;
        Ok(Money::new(amount, self.asset))
    }

    pub fn checked_sub(self, other: Money) -> Result<Money, MoneyError> {
        self.same_asset(other)?;
        let amount = self
            .amount
            .checked_sub(other.amount)
            .ok_or(MoneyError::Overflow)?;
        Ok(Money::new(amount, self.asset))
    }

    pub const fn is_negative(self) -> bool {
        self.amount < 0
    }

    fn same_asset(self, other: Money) -> Result<(), MoneyError> {
        if self.asset == other.asset {
            Ok(())
        } else {
            Err(MoneyError::AssetMismatch(self.asset, other.asset))
        }
    }
}

impl fmt::Display for Money {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let unit = 10_i64.pow(self.asset.decimals());
        let abs = self.amount.unsigned_abs();
        let whole = abs / unit as u64;
        let cents = (abs % unit as u64) / (unit as u64 / 100);
        let sign = if self.amount < 0 { "-" } else { "" };
        write!(f, "{sign}{whole}.{cents:02} {}", self.asset.code())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn adds_and_subtracts_in_minor_units() {
        let a = Money::usd(12_500_000);
        let b = Money::usd(2_500_000);
        assert_eq!(a.checked_add(b), Ok(Money::usd(15_000_000)));
        assert_eq!(b.checked_sub(a), Ok(Money::usd(-10_000_000)));
    }

    #[test]
    fn refuses_to_mix_assets() {
        let usd = Money::usd(1);
        let usdc = Money::new(1, Asset::Usdc);
        assert_eq!(
            usd.checked_add(usdc),
            Err(MoneyError::AssetMismatch(Asset::Usd, Asset::Usdc))
        );
    }

    #[test]
    fn overflow_is_an_error_not_a_wrap() {
        assert_eq!(
            Money::usd(i64::MAX).checked_add(Money::usd(1)),
            Err(MoneyError::Overflow)
        );
    }

    #[test]
    fn displays_for_logs() {
        assert_eq!(Money::usd(12_500_000).to_string(), "12.50 USD");
        assert_eq!(Money::usd(-1_990_000).to_string(), "-1.99 USD");
    }

    #[test]
    fn serializes_like_the_api() {
        let json = serde_json::to_string(&Money::usd(40_000_000)).unwrap();
        assert_eq!(json, r#"{"amount":40000000,"asset":"USD"}"#);
    }
}
