import 'package:flutter/material.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';
import 'package:kast_ui_kit/src/tokens/kast_space.dart';
import 'package:kast_ui_kit/src/widgets/kast_icon.dart';

class KastNavItem {
  const KastNavItem(this.icon, this.label);

  final KastIcons icon;
  final String label;
}

class KastBottomNav extends StatelessWidget {
  const KastBottomNav({required this.items, required this.currentIndex, required this.onTap, super.key});

  final List<KastNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.kastColors;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final text = Theme.of(context).textTheme.bodySmall!;

    return SafeArea(
      minimum: const EdgeInsets.only(bottom: KastSpace.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: KastSpace.screen + 6),
        child: Container(
          height: 76,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: KastPalette.navBar.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(KastRadius.pill),
            border: Border.all(color: colors.tileHigh),
            boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 24, offset: Offset(0, 8))],
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == currentIndex,
                    button: true,
                    label: items[i].label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        decoration: BoxDecoration(
                          color: i == currentIndex ? Colors.black.withValues(alpha: 0.55) : Colors.transparent,
                          borderRadius: BorderRadius.circular(KastRadius.pill),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 4,
                          children: [
                            KastIcon(items[i].icon, color: i == currentIndex ? onSurface : colors.muted),
                            Text(
                              items[i].label,
                              maxLines: 1,
                              style: text.copyWith(
                                color: i == currentIndex ? onSurface : colors.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
