import 'package:flutter/material.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: onBack,
        tooltip: 'Back',
        icon: const KastIcon(KastIcons.arrowLeft, size: 28),
      ),
      const Spacer(),
      const IconButton(
        onPressed: null,
        tooltip: 'Support',
        icon: KastIcon(KastIcons.waiter, size: 28),
      ),
    ],
  );
}
