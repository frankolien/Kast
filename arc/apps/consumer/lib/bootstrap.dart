import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:kast_consumer/app.dart';
import 'package:kast_consumer/di/injection.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_local_store/kast_local_store.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.init();
  await configureDependencies(sl);
  sl<AuthBloc>().add(const AuthStarted());
  runApp(const KastApp());
}
