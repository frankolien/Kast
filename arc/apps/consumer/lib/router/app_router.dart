import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cards/feature_cards.dart';
import 'package:feature_home/feature_home.dart';
import 'package:feature_onboarding/feature_onboarding.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kast_consumer/router/bloc_refresh.dart';
import 'package:kast_consumer/router/route_guard.dart';
import 'package:kast_consumer/shell/app_shell.dart';
import 'package:kast_consumer/shell/placeholder_tab.dart';
import 'package:kast_consumer/shell/profile_screen.dart';

GoRouter buildRouter(GetIt sl) {
  final auth = sl<AuthBloc>();
  final onboarding = sl<OnboardingCubit>();

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: Listenable.merge([BlocRefresh(auth.stream), BlocRefresh(onboarding.stream)]),
    redirect: (context, state) => guardRoute(auth: auth.state, onboarding: onboarding.state, at: state.matchedLocation),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.welcome,
        builder: (context, _) => WelcomeScreen(
          onSignUp: () => context.push(Routes.signUp),
          onLogIn: () => context.push(Routes.logIn),
        ),
        routes: [for (final flow in PhoneFlow.values) _phoneRoute(sl, flow)],
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingLoadingScreen(),
        routes: [
          GoRoute(
            path: ':step',
            pageBuilder: (_, state) {
              final step = OnboardingStep.fromPath(state.pathParameters['step']) ?? OnboardingStep.biometrics;
              return NoTransitionPage(key: state.pageKey, child: OnboardingStepScreen(step: step));
            },
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, _) => HomeScreen(
                  createHome: () => sl<HomeCubit>(),
                  visibility: sl<BalanceVisibilityCubit>(),
                  onAvatarTap: () => context.push(Routes.profile),
                ),
                routes: [
                  GoRoute(
                    path: 'profile',
                    builder: (_, _) => ProfileScreen(visibility: sl<BalanceVisibilityCubit>()),
                  ),
                ],
              ),
            ],
          ),
          _branch(Routes.accounts, (_) => const PlaceholderTab(title: 'Accounts', season: 'Season 4')),
          _branch(Routes.payments, (_) => const PlaceholderTab(title: 'Payments', season: 'Season 4')),
          _branch(Routes.cards, (_) => CardsScreen(createBloc: () => sl<CardsBloc>())),
          _branch(Routes.wealth, (_) => const PlaceholderTab(title: 'Wealth', season: 'Season 6')),
        ],
      ),
    ],
  );
}

StatefulShellBranch _branch(String path, Widget Function(BuildContext) screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, _) => screen(context))],
);

GoRoute _phoneRoute(GetIt sl, PhoneFlow flow) => GoRoute(
  path: flow == PhoneFlow.signUp ? 'sign-up' : 'log-in',
  builder: (context, _) => PhoneScreen(
    createCubit: () => sl<PhoneCubit>(param1: flow),
    onBack: context.pop,
    onCodeSent: (challenge) => context.push(Routes.verify(flow), extra: challenge),
  ),
  routes: [
    GoRoute(
      path: 'verify',
      redirect: (_, state) => state.extra is OtpChallenge ? null : Routes.welcome,
      builder: (context, state) => OtpScreen(
        challenge: state.extra! as OtpChallenge,
        createCubit: (challenge) => sl<OtpCubit>(param1: challenge),
        onBack: context.pop,
        onVerified: () => sl<AuthBloc>().add(const SessionStarted()),
      ),
    ),
  ],
);
