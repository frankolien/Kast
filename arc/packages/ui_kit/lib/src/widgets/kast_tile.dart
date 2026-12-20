import 'package:flutter/material.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';
import 'package:kast_ui_kit/src/tokens/kast_space.dart';
import 'package:kast_ui_kit/src/widgets/kast_icon.dart';

class KastTile extends StatelessWidget {
  const KastTile({required this.icon, required this.label, required this.onTap, super.key, this.labelWidget});

  final KastIcons icon;
  final String label;
  final VoidCallback? onTap;

  final Widget? labelWidget;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: context.kastColors.tile,
        borderRadius: BorderRadius.circular(KastRadius.tile),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: KastSpace.lg, horizontal: KastSpace.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                KastIcon(icon, size: 26),
                const SizedBox(height: KastSpace.sm),
                DefaultTextStyle(
                  style: text.labelMedium!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  child: labelWidget ?? Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
