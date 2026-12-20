import 'package:flutter/material.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';
import 'package:kast_ui_kit/src/tokens/kast_space.dart';

class KastCard extends StatelessWidget {
  const KastCard({required this.child, super.key, this.padding = const EdgeInsets.all(KastSpace.lg), this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.kastColors.tile,
      borderRadius: BorderRadius.circular(KastRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class KastCardHeader extends StatelessWidget {
  const KastCardHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        Icon(Icons.chevron_right, color: context.kastColors.muted),
      ],
    );
  }
}
