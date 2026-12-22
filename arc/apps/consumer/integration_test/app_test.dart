import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kast_consumer/main.dart' as app;
import 'package:kast_core/kast_core.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

const _pause = bool.fromEnvironment('E2E_PAUSE');

Future<void> _hold(WidgetTester tester, String name) async {
  if (!_pause) return;
  debugPrint('E2E_HOLD $name');
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 4)));
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign up with a phone code, walk onboarding, see balances, freeze and unfreeze a card', (tester) async {
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));

    if (find.text('Sign up').evaluate().isEmpty) {
      sl<AuthBloc>().add(const SignOutRequested());
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }
    await _hold(tester, 'welcome');
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final national = '80${(DateTime.now().millisecondsSinceEpoch % 100000000).toString().padLeft(8, '0')}';
    await tester.enterText(find.byKey(const Key('phone-input')), national);
    await tester.pumpAndSettle();
    await _hold(tester, 'phone');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('Enter the code'), findsOneWidget);
    final devCode = tester.widget<KastTag>(find.byKey(const Key('dev-code'))).label.split(' ').last;
    await _hold(tester, 'otp');
    await tester.enterText(find.byKey(const Key('kast-code-input')), devCode);
    await tester.pumpAndSettle(const Duration(seconds: 2));

    for (final (title, action) in [
      ('Enable Face ID / Touch ID', 'Skip'),
      ('Claim your KAST Tag', 'Skip'),
      ('Find your friends on KAST', 'Continue'),
      ('Terms and Conditions', 'Accept all and continue'),
      ('Verify your identity', 'Start verification'),
      ('Verification status', 'Continue'),
    ]) {
      expect(find.text(title), findsOneWidget, reason: 'expected the "$title" step');
      await _hold(tester, 'onboarding_$title');
      await tester.tap(find.text(action));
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
