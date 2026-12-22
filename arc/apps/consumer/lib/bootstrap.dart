import 'package:feature_auth/feature_auth.dart';
import 'package:feature_onboarding/feature_onboarding.dart';
import 'package:flutter/widgets.dart';
import 'package:kast_consumer/app.dart';
import 'package:kast_consumer/di/injection.dart';
import 'package:kast_consumer/session/session_coordinator.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_local_store/kast_local_store.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.init();
  await configureDependencies(sl);
  sl.registerSingleton(
    SessionCoordinator(auth: sl<AuthBloc>(), onboarding: sl<OnboardingCubit>()),
    dispose: (c) => c.dispose(),
  );
  sl<AuthBloc>().add(const AuthStarted());
  runApp(const KastApp());
}
