import 'package:flutter/material.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';
import 'package:kast_ui_kit/src/widgets/kast_pill.dart';

enum StatusTone { neutral, success, danger, warning }

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.tone = StatusTone.neutral});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.kastColors;
    return switch (tone) {
      StatusTone.neutral => KastTag(label),
      StatusTone.success => KastTag(label, color: colors.mint),
      StatusTone.danger => KastTag(label, color: colors.danger, background: colors.dangerBg),
      StatusTone.warning => KastTag(label, color: colors.cardGold),
    };
  }
}
