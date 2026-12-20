import 'package:flutter/material.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';
import 'package:kast_ui_kit/src/tokens/kast_space.dart';
import 'package:kast_ui_kit/src/widgets/kast_icon.dart';

class KastPillButton extends StatelessWidget {
  const KastPillButton({
    required this.label,
    required this.onTap,
    super.key,
    this.leading,
    this.trailingChevron = false,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget? leading;
  final bool trailingChevron;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = context.kastColors;
    final text = Theme.of(context).textTheme;
    return Material(
      color: colors.tileHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: dense ? 14 : 18, vertical: dense ? 8 : 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              ?leading,
              Text(label, style: (dense ? text.labelMedium : text.labelLarge)),
              if (trailingChevron) KastIcon(KastIcons.chevronRight, size: 16, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class MembershipPill extends StatelessWidget {
  const MembershipPill(this.tier, {super.key, this.onTap});

  final String tier;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return KastPillButton(
      label: tier,
      dense: true,
      onTap: onTap,
      leading: const KastIcon(KastIcons.verifiedBadge, size: 16),
    );
  }
}

class KastTag extends StatelessWidget {
  const KastTag(this.label, {super.key, this.color, this.background, this.leading});

  final String label;
  final Color? color;
  final Color? background;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.kastColors;
    final fg = color ?? colors.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: KastSpace.sm, vertical: 3),
      decoration: BoxDecoration(
        color: background ?? fg.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(KastSpace.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: KastSpace.xs,
        children: [
          ?leading,
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
