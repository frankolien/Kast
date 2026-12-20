import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_ui_kit/kast_ui_kit.dart';

void main() {
  test('formats with grouping and symbol', () {
    expect(MoneyText.format(const Money.usd(1250000000)), r'$1,250.00');
    expect(MoneyText.format(const Money.usd(-12400000)), r'-$12.40');
    expect(MoneyText.format(const Money.usd(25000000), showSign: true), r'+$25.00');
    expect(MoneyText.format(const Money(185000000, 'NGN', decimals: 2)), '₦1,850,000.00');
  });

  testWidgets('hides the amount when asked', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: KastTheme.dark(), home: const MoneyText(Money.usd(1000000), hidden: true)),
    );
    expect(find.text('••••••'), findsOneWidget);
    expect(find.text(r'$1.00'), findsNothing);
  });
}
