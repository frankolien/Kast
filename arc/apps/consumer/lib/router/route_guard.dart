import 'package:feature_auth/feature_auth.dart';
import 'package:feature_onboarding/feature_onboarding.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const signUp = '/welcome/sign-up';
  static const logIn = '/welcome/log-in';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const profile = '/home/profile';
  static const accounts = '/accounts';
  static const payments = '/payments';
  static const cards = '/cards';
  static const wealth = '/wealth';

  static String verify(PhoneFlow flow) => '${flow == PhoneFlow.signUp ? signUp : logIn}/verify';

  static String onboardingStep(OnboardingStep step) => '$onboarding/${step.path}';
}

String? guardRoute({required AuthState auth, required OnboardingState onboarding, required String at}) {
  final target = switch (auth) {
    AuthUnknown() => Routes.splash,
    SignedOut() when at.startsWith(Routes.welcome) => null,
    SignedOut() => Routes.welcome,
    SignedIn() => switch (onboarding.step) {
      null => Routes.onboarding,
      OnboardingStep.done => null,
      final step => Routes.onboardingStep(step),
    },
  };
  if (target != null) return at == target ? null : target;
  if (auth is SignedOut) return null;

  final beforeApp = at == Routes.splash || at.startsWith(Routes.welcome) || at.startsWith(Routes.onboarding);
  return beforeApp ? Routes.home : null;
}
