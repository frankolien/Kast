import 'package:flutter/material.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';

class KastBackground extends StatelessWidget {
  const KastBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: KastPalette.bg,
        gradient: RadialGradient(
          center: Alignment(1.1, -1.05),
          radius: 1.6,
          colors: [KastPalette.bgGlow, KastPalette.bg],
          stops: [0, 0.75],
        ),
      ),
      child: child,
    );
  }
}
