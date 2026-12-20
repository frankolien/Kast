import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kast_consumer/main.dart' as app;

const _pause = bool.fromEnvironment('E2E_PAUSE');

Future<void> _hold(WidgetTester tester, String name) async {
  if (!_pause) return;
  debugPrint('E2E_HOLD $name');
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 4)));
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign in (dev), see balances, freeze and unfreeze a card', (tester) async {
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final devButton = find.text('Log in');
    if (devButton.evaluate().isNotEmpty) {
      await _hold(tester, 'welcome');
      await tester.tap(devButton);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }

    expect(find.text('Total balance'), findsOneWidget);
    expect(find.text(r'$1,750.00'), findsOneWidget);
    expect(find.text('Get 8% on USD balance'), findsOneWidget);
    await _hold(tester, 'home');
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await _hold(tester, 'home_scrolled');

    await tester.tap(find.text('Cards').last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Cards'), findsWidgets);
    await _hold(tester, 'cards');

    final freezeButtons = find.widgetWithText(FilledButton, 'Freeze');
    final frozenBefore = find.text('Frozen').evaluate().length;
    await tester.ensureVisible(freezeButtons.first);
    await tester.pumpAndSettle();
    await tester.tap(freezeButtons.first);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Frozen').evaluate().length, greaterThan(frozenBefore));

    final unfreeze = find.widgetWithText(FilledButton, 'Unfreeze').first;
    await tester.ensureVisible(unfreeze);
    await tester.pumpAndSettle();
    await tester.tap(unfreeze);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Frozen').evaluate().length, frozenBefore);
  });
}
