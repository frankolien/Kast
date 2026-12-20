import 'dart:async';

import 'package:feature_home/src/domain/entities/account.dart';
import 'package:feature_home/src/presentation/bloc/balance_visibility_cubit.dart';
import 'package:feature_home/src/presentation/bloc/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.createHome, required this.visibility, super.key, this.onAvatarTap});

  final HomeCubit Function() createHome;
  final BalanceVisibilityCubit visibility;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = createHome();
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider.value(value: visibility),
      ],
      child: HomeView(onAvatarTap: onAvatarTap),
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key, this.onAvatarTap});

  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) => switch (state) {
            HomeLoading() => const Center(child: CircularProgressIndicator()),
            HomeFailure(:final failure) => _ErrorView(failure: failure),
            HomeLoaded() => RefreshIndicator(
              onRefresh: context.read<HomeCubit>().refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(KastSpace.screen, KastSpace.sm, KastSpace.screen, 120),
                children: [
                  _TopBar(onAvatarTap: onAvatarTap),
                  const SizedBox(height: KastSpace.xxl),
                  _BalanceCarousel(state: state),
                  const SizedBox(height: KastSpace.xl),
                  const _ActionTiles(),
                  const SizedBox(height: KastSpace.lg),
                  const _UpgradeCard(),
                  const SizedBox(height: KastSpace.lg),
                  const _RewardsCard(),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }
}

void _soon(BuildContext context, String season) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Coming in $season.')));

class _TopBar extends StatelessWidget {
  const _TopBar({this.onAvatarTap});

  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.kastColors;
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Profile',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onAvatarTap,
            child: CircleAvatar(
              radius: 22,
              backgroundColor: colors.tile,
              child: KastIcon(KastIcons.usersSingle, size: 20, color: colors.muted),
            ),
          ),
        ),
        Expanded(
          child: Center(child: MembershipPill('Standard', onTap: () => _soon(context, 'Season 5'))),
        ),
        IconButton(
          tooltip: 'Concierge',
          onPressed: () => _soon(context, 'the bonus season'),
          icon: const KastIcon(KastIcons.waiter),
        ),
      ],
    );
  }
}

class _BalanceCarousel extends StatefulWidget {
  const _BalanceCarousel({required this.state});

  final HomeLoaded state;

  @override
  State<_BalanceCarousel> createState() => _BalanceCarouselState();
}

class _BalanceCarouselState extends State<_BalanceCarousel> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pages = <(String, Money)>[
      ('Total balance', state.total),
      for (final a in state.accounts)
        (
          switch (a.type) {
            AccountType.spend => 'USD balance',
            AccountType.reserve => 'Reserve balance',
          },
          a.available,
        ),
    ];
    final reserveApy = state.accounts.where((a) => a.type == AccountType.reserve).firstOrNull?.apyBps;

    return Column(
      children: [
        SizedBox(
          height: 104,
          child: PageView.builder(
            itemCount: pages.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => _BalancePage(label: pages[i].$1, amount: pages[i].$2),
          ),
        ),
        if (state.staleBecause != null) ...[
          const SizedBox(height: KastSpace.sm),
          const StatusChip('Offline · last known balance', tone: StatusTone.warning),
        ],
        if (reserveApy != null) ...[
          const SizedBox(height: KastSpace.lg),
          KastPillButton(
            label: 'Get ${_percent(reserveApy)} on USD balance',
            trailingChevron: true,
            onTap: () => _soon(context, 'Season 6'),
          ),
        ],
        const SizedBox(height: KastSpace.xl),
        PageDots(count: pages.length, index: _page),
      ],
    );
  }

  static String _percent(int bps) => '${(bps / 100).toStringAsFixed(bps % 100 == 0 ? 0 : 2)}%';
}

class _BalancePage extends StatelessWidget {
  const _BalancePage({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    final visible = context.watch<BalanceVisibilityCubit>().state;
    final text = Theme.of(context).textTheme;
    final muted = context.kastColors.muted;
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(KastRadius.pill),
          onTap: context.read<BalanceVisibilityCubit>().toggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: KastSpace.sm, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Text(label, style: text.bodyLarge?.copyWith(color: muted)),
                KastIcon(
                  visible ? KastIcons.show : KastIcons.hide,
                  size: 20,
                  color: muted,
                  semanticLabel: visible ? 'Hide balance' : 'Show balance',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KastSpace.sm),
        MoneyText(amount, hidden: !visible, style: text.displayLarge),
      ],
    );
  }
}

class _ActionTiles extends StatelessWidget {
  const _ActionTiles();

  @override
  Widget build(BuildContext context) {
    final mint = context.kastColors.mint;
    return Column(
      spacing: KastSpace.sm,
      children: [
        Row(
          spacing: KastSpace.sm,
          children: [
            Expanded(
              child: KastTile(icon: KastIcons.add, label: 'Add money', onTap: () => _soon(context, 'Season 4')),
            ),
            Expanded(
              child: KastTile(icon: KastIcons.bank, label: 'Details', onTap: () => _soon(context, 'Season 4')),
            ),
            Expanded(
              child: KastTile(icon: KastIcons.qr, label: 'K-Tag', onTap: () => _soon(context, 'Season 4')),
            ),
            Expanded(
              child: KastTile(icon: KastIcons.more, label: 'Hub', onTap: () => _soon(context, 'Season 4')),
            ),
          ],
        ),
        Row(
          spacing: KastSpace.sm,
          children: [
            Expanded(
              child: KastTile(icon: KastIcons.rewards, label: 'Rewards', onTap: () => _soon(context, 'Season 6')),
            ),
            Expanded(
              child: KastTile(
                icon: KastIcons.referMan,
                label: r'Earn up to $1,100',
                onTap: () => _soon(context, 'Season 6'),
                labelWidget: Text.rich(
                  TextSpan(
                    text: 'Earn up to ',
                    children: [
                      TextSpan(
                        text: r'$1,100',
                        style: TextStyle(color: mint),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  const _UpgradeCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return KastCard(
      padding: EdgeInsets.zero,
      onTap: () => _soon(context, 'Season 5'),
      child: SizedBox(
        height: 120,
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: 8,
              bottom: 8,
              child: Image.asset('assets/images/cards_3d.webp', package: 'kast_ui_kit', fit: BoxFit.contain),
            ),
            Padding(
              padding: const EdgeInsets.all(KastSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Upgrade membership', style: text.titleMedium),
                  const SizedBox(height: KastSpace.xs),
                  Text(
                    'Enjoy premium cards\n& higher rewards',
                    style: text.bodyMedium?.copyWith(color: context.kastColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardsCard extends StatelessWidget {
  const _RewardsCard();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = context.kastColors;
    return KastCard(
      onTap: () => _soon(context, 'Season 6'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KastCardHeader('Rewards'),
          const SizedBox(height: KastSpace.lg),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: KastSpace.sm,
                  children: [
                    MoneyText(const Money.usd(0), style: text.headlineMedium),
                    KastTag(
                      r'$0.00 redeemed',
                      color: colors.mint,
                      leading: KastIcon(KastIcons.coins, size: 14, color: colors.mint),
                    ),
                  ],
                ),
              ),
              KastPillButton(label: 'Redeem', onTap: () => _soon(context, 'Season 6')),
            ],
          ),
          const SizedBox(height: KastSpace.lg),
          const Divider(),
          const SizedBox(height: KastSpace.md),
          Row(
            children: [
              KastIcon(KastIcons.cards, color: colors.mint),
              const SizedBox(width: KastSpace.md),
              Expanded(
                child: Text('Cashback', style: text.titleMedium?.copyWith(color: colors.mint)),
              ),
              Text('1.5%', style: text.bodyLarge),
              const SizedBox(width: KastSpace.sm),
              Icon(Icons.chevron_right, color: colors.muted),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final message = switch (failure) {
      Network() => "Can't reach Kast. Check your connection.",
      _ => failure.message ?? 'Something went wrong.',
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KastSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: KastSpace.lg,
          children: [
            Text(message, textAlign: TextAlign.center),
            KastButton(label: 'Try again', onPressed: context.read<HomeCubit>().refresh),
          ],
        ),
      ),
    );
  }
}
