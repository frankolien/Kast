import 'package:feature_auth/feature_auth.dart';
import 'package:feature_onboarding/feature_onboarding.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kast_consumer/router/route_guard.dart';

void main() {
  String? go(AuthState auth, {OnboardingStep? step, String at = Routes.home}) =>
      guardRoute(auth: auth, onboarding: OnboardingState(step: step), at: at);

  test('signed out users stay on welcome and its sign up / log in screens', () {
    expect(go(const SignedOut()), Routes.welcome);
    expect(go(const SignedOut(), at: Routes.welcome), isNull);
    expect(go(const SignedOut(), at: Routes.signUp), isNull);
    expect(go(const SignedOut(), at: Routes.verify(PhoneFlow.logIn)), isNull);
    expect(go(const SignedOut(), at: '/onboarding/kyc'), Routes.welcome);
  });

  test('a signed in user mid onboarding is held on their step', () {
    expect(go(const SignedIn(), step: OnboardingStep.terms), '/onboarding/terms');
    expect(go(const SignedIn(), step: OnboardingStep.biometrics, at: Routes.verify(PhoneFlow.signUp)), '/onboarding/biometrics');
    expect(go(const SignedIn(), step: OnboardingStep.terms, at: Routes.cards), '/onboarding/terms');
    expect(go(const SignedIn(), step: OnboardingStep.terms, at: '/onboarding/terms'), isNull);
  });

  test('an unknown step shows the onboarding loader', () {
    expect(go(const SignedIn()), Routes.onboarding);
  });

  test('once onboarding is done, pre-app routes go home and app routes are allowed', () {
    expect(go(const SignedIn(), step: OnboardingStep.done, at: '/onboarding/kyc'), Routes.home);
    expect(go(const SignedIn(), step: OnboardingStep.done, at: Routes.welcome), Routes.home);
    expect(go(const SignedIn(), step: OnboardingStep.done, at: Routes.verify(PhoneFlow.signUp)), Routes.home);
    expect(go(const SignedIn(), step: OnboardingStep.done, at: Routes.cards), isNull);
  });
}
