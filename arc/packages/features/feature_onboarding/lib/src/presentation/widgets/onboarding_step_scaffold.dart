import 'package:flutter/material.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class OnboardingStepScaffold extends StatelessWidget {
  const OnboardingStepScaffold({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    super.key,
    this.body,
    this.onSkip,
    this.busy = false,
    this.failure,
  });

  final KastIcons icon;
  final String title;
  final String subtitle;
  final Widget? body;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback? onSkip;
  final bool busy;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = context.kastColors;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: KastSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 72),
              KastIcon(icon, size: 48),
              const SizedBox(height: KastSpace.xl),
              Text(title, style: text.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w500)),
              const SizedBox(height: KastSpace.sm),
              Text(subtitle, style: text.bodyMedium?.copyWith(color: colors.muted, height: 1.4)),
              if (body != null) ...[const SizedBox(height: KastSpace.xl), body!],
              if (failure != null) ...[
                const SizedBox(height: KastSpace.lg),
                StatusChip(_message(failure!), tone: StatusTone.warning),
              ],
              const Spacer(),
              KastButton(label: primaryLabel, loading: busy, onPressed: onPrimary),
              SizedBox(
                height: 56,
                child: Center(
                  child: onSkip == null
                      ? null
                      : TextButton(
                          onPressed: busy ? null : onSkip,
                          style: TextButton.styleFrom(foregroundColor: colors.muted),
                          child: const Text('Skip'),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _message(Failure failure) => switch (failure) {
    Network() => "Can't reach KAST. Check your connection.",
    _ => 'Something went wrong. Try again.',
  };
}
