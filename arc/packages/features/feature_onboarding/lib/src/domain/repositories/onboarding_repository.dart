import 'package:feature_onboarding/src/domain/entities/onboarding_step.dart';
import 'package:kast_core/kast_core.dart';

abstract interface class OnboardingRepository {
  Future<Result<OnboardingStep>> current();

  Future<Result<OnboardingStep>> complete(OnboardingStep step);

  Future<Result<OnboardingStep>> skip(OnboardingStep step);
}
