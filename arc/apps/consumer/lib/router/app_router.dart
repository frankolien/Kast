import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cards/feature_cards.dart';
import 'package:feature_home/feature_home.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kast_consumer/router/bloc_refresh.dart';
import 'package:kast_consumer/shell/app_shell.dart';
import 'package:kast_consumer/shell/placeholder_tab.dart';
import 'package:kast_consumer/shell/profile_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const profile = '/home/profile';
  static const accounts = '/accounts';
  static const payments = '/payments';
  static const cards = '/cards';
  static const wealth = '/wealth';
}

GoRouter buildRouter(GetIt sl) {
  final auth = sl<AuthBloc>();

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: BlocRefresh(auth.stream),
    redirect: (context, state) {
      final at = state.matchedLocation;
      final target = switch (auth.state) {
        AuthUnknown() => Routes.splash,
        SignedOut() => Routes.welcome,
        NeedsKyc() => Routes.onboarding,
        SignedIn() => null,
      };
      if (target != null) return at == target ? null : target;
      const preAuth = {Routes.splash, Routes.welcome, Routes.onboarding};
      return preAuth.contains(at) ? Routes.home : null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const PlaceholderTab(title: 'Verify your identity', season: 'Season 3'),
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
