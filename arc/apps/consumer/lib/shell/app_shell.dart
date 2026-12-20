import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const items = [
    KastNavItem(KastIcons.home, 'Home'),
    KastNavItem(KastIcons.accounts, 'Accounts'),
    KastNavItem(KastIcons.twoWay, 'Payments'),
    KastNavItem(KastIcons.cards, 'Cards'),
    KastNavItem(KastIcons.coins, 'Wealth'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: KastBottomNav(
        items: items,
        currentIndex: shell.currentIndex,
        onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
