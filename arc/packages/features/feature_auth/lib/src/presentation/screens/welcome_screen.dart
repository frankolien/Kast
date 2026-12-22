import 'package:feature_auth/src/domain/repositories/auth_repository.dart';
import 'package:feature_auth/src/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const _lines = <(String, double)>[
    ('THE WORLD IS UNPREDICTABLE.', 0.92),
    ('YOUR MONEY\nSHOULDN’T BE.', 0.82),
    ('KAST GIVES YOU A STABLE DOLLAR\nACCOUNT.', 0.72),
    ('STORE, EARN, MOVE\nAND SPEND GLOBALLY.', 0.62),
    ('ACROSS BORDERS.\nACROSS CURRENCIES.', 0.55),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final busy = state is SignedOut ? state.busy : null;
    void start(DevSessionKind kind) => context.read<AuthBloc>().add(DevSessionRequested(kind));

    final manifesto = Theme.of(
      context,
    ).textTheme.headlineSmall?.copyWith(fontSize: 21, height: 1.1, fontWeight: FontWeight.w300, letterSpacing: -0.5);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/onboarding_bg.png',
              package: 'kast_ui_kit',
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: KastSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: KastSpace.md),
                  const Align(alignment: Alignment.centerRight, child: _LanguagePill()),
                  const SizedBox(height: KastSpace.lg),
                  const KastLogo.full(height: 30),
                  const SizedBox(height: KastSpace.lg),
                  for (final (line, opacity) in _lines) ...[
                    Text(
                      line,
                      style: manifesto?.copyWith(color: Colors.white.withValues(alpha: opacity)),
                    ),
                    const SizedBox(height: KastSpace.xl),
                  ],
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'WELCOME TO KAST.\n',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                        ),
                        const TextSpan(
                          text: 'KEEP IT STABLE.',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                    style: manifesto,
                  ),
                  if (state case SignedOut(expired: true)) ...[
                    const SizedBox(height: KastSpace.lg),
                    const StatusChip('Your session ended. Log in again.', tone: StatusTone.warning),
                    
                  ],
                  const Spacer(),
                  KastButton(
                    label: 'Sign up',
                    loading: busy == DevSessionKind.signUp,
                    onPressed: busy == null ? () => start(DevSessionKind.signUp) : null,
                  ),
                  const SizedBox(height: KastSpace.lg),
                  KastButton(
                    label: 'Log in',
                    loading: busy == DevSessionKind.logIn,
                    onPressed: busy == null ? () => start(DevSessionKind.logIn) : null,
                  ),
                  const SizedBox(height: KastSpace.lg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
    decoration: BoxDecoration(color: context.kastColors.tile, borderRadius: BorderRadius.circular(KastRadius.pill)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Text('English (US)', style: Theme.of(context).textTheme.labelMedium),
        const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
      ],
    ),
  );
}
