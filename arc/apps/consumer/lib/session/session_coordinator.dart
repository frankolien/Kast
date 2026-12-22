import 'dart:async';

import 'package:feature_auth/feature_auth.dart';
import 'package:feature_onboarding/feature_onboarding.dart';

class SessionCoordinator {
  SessionCoordinator({required AuthBloc auth, required OnboardingCubit onboarding}) : _onboarding = onboarding {
    _sub = auth.stream.listen(_onAuth);
  }

  final OnboardingCubit _onboarding;
  late final StreamSubscription<AuthState> _sub;

  void _onAuth(AuthState state) {
    switch (state) {
      case SignedIn():
        unawaited(_onboarding.load());
      case SignedOut():
        _onboarding.reset();
      case AuthUnknown():
        break;
    }
  }

  Future<void> dispose() => _sub.cancel();
}
