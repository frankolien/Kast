import 'package:flutter/material.dart';

class KastButton extends StatelessWidget {
  const KastButton({required this.label, required this.onPressed, super.key, this.loading = false, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final child = loading
        ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: onPrimary))
        : Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: icon == null || loading
          ? child
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(icon, size: 20),
                Flexible(child: child),
              ],
            ),
    );
  }
}
