use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum OnboardingStep {
    Biometrics,
    KastTag,
    Contacts,
    Terms,
    Kyc,
    KycReview,
    Done,
}

impl OnboardingStep {
    pub const FIRST: Self = Self::Biometrics;

    pub fn next(self) -> Self {
        match self {
            Self::Biometrics => Self::KastTag,
            Self::KastTag => Self::Contacts,
            Self::Contacts => Self::Terms,
            Self::Terms => Self::Kyc,
            Self::Kyc => Self::KycReview,
            Self::KycReview | Self::Done => Self::Done,
        }
    }

    pub fn is_skippable(self) -> bool {
        matches!(self, Self::Biometrics | Self::KastTag | Self::Contacts)
    }
}

#[derive(Debug, thiserror::Error, PartialEq, Eq)]
pub enum OnboardingError {
    #[error("onboarding is already finished")]
    AlreadyDone,
    #[error("expected step {expected:?}, got {got:?}")]
    OutOfOrder {
        expected: OnboardingStep,
        got: OnboardingStep,
    },
    #[error("step {0:?} can't be skipped")]
    NotSkippable(OnboardingStep),
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub struct Onboarding {
    pub step: OnboardingStep,
}

impl Onboarding {
    pub fn new() -> Self {
        Self {
            step: OnboardingStep::FIRST,
        }
    }

    pub fn finished() -> Self {
        Self {
            step: OnboardingStep::Done,
        }
    }

    pub fn is_done(&self) -> bool {
        self.step == OnboardingStep::Done
    }

    pub fn complete(&mut self, step: OnboardingStep) -> Result<OnboardingStep, OnboardingError> {
        self.check_current(step)?;
        self.step = step.next();
        Ok(self.step)
    }

    pub fn skip(&mut self, step: OnboardingStep) -> Result<OnboardingStep, OnboardingError> {
        self.check_current(step)?;
        if !step.is_skippable() {
            return Err(OnboardingError::NotSkippable(step));
        }
        self.step = step.next();
        Ok(self.step)
    }

    fn check_current(&self, step: OnboardingStep) -> Result<(), OnboardingError> {
        if self.is_done() {
            return Err(OnboardingError::AlreadyDone);
        }
        if step != self.step {
            return Err(OnboardingError::OutOfOrder {
                expected: self.step,
                got: step,
            });
        }
        Ok(())
    }
}

impl Default for Onboarding {
    fn default() -> Self {
        Self::new()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use OnboardingStep::*;

    #[test]
    fn walks_every_step_in_order() {
        let mut o = Onboarding::new();
        for step in [Biometrics, KastTag, Contacts, Terms, Kyc, KycReview] {
            o.complete(step).unwrap();
        }
        assert!(o.is_done());
    }

    #[test]
    fn refuses_to_jump_ahead() {
        let mut o = Onboarding::new();
        assert_eq!(
            o.complete(Terms),
            Err(OnboardingError::OutOfOrder {
                expected: Biometrics,
                got: Terms
            })
        );
        assert_eq!(o.step, Biometrics);
    }

    #[test]
    fn optional_steps_can_be_skipped_but_kyc_cannot() {
        let mut o = Onboarding::new();
        o.skip(Biometrics).unwrap();
        o.skip(KastTag).unwrap();
        o.skip(Contacts).unwrap();
        assert_eq!(o.skip(Terms), Err(OnboardingError::NotSkippable(Terms)));
        o.complete(Terms).unwrap();
        assert_eq!(o.skip(Kyc), Err(OnboardingError::NotSkippable(Kyc)));
    }

    #[test]
    fn nothing_moves_after_done() {
        let mut o = Onboarding::finished();
        assert_eq!(o.complete(Done), Err(OnboardingError::AlreadyDone));
    }

    #[test]
    fn steps_serialize_as_snake_case() {
        assert_eq!(serde_json::to_string(&KastTag).unwrap(), "\"kast_tag\"");
        assert_eq!(serde_json::to_string(&KycReview).unwrap(), "\"kyc_review\"");
    }
}
