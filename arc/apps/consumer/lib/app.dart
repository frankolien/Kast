import 'package:feature_auth/feature_auth.dart';
import 'package:feature_onboarding/feature_onboarding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kast_consumer/router/app_router.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class KastApp extends StatefulWidget {
  const KastApp({super.key});

  @override
  State<KastApp> createState() => _KastAppState();
}

class _KastAppState extends State<KastApp> {
  late final GoRouter _router = buildRouter(sl);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<AuthBloc>()),
        BlocProvider.value(value: sl<OnboardingCubit>()),
      ],
      child: MaterialApp.router(
        title: 'KAST',
        debugShowCheckedModeBanner: false,
        theme: KastTheme.dark(),
        routerConfig: _router,
        builder: (context, child) => KastBackground(child: child!),
      ),
    );
  }
}
