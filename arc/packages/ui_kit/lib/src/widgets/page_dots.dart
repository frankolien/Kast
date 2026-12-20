import 'package:flutter/material.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';

class PageDots extends StatelessWidget {
  const PageDots({required this.count, required this.index, super.key});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final muted = context.kastColors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == index ? 24 : 5,
            height: 5,
            decoration: BoxDecoration(
              color: i == index ? Theme.of(context).colorScheme.onSurface : muted.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
