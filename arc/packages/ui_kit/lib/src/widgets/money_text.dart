import 'package:flutter/material.dart';
import 'package:kast_core/kast_core.dart';
import 'package:kast_ui_kit/src/tokens/kast_type.dart';

class MoneyText extends StatelessWidget {
  const MoneyText(this.money, {super.key, this.hidden = false, this.style, this.showSign = false});

  final Money money;
  final bool hidden;
  final TextStyle? style;

  final bool showSign;

  static String format(Money money, {bool showSign = false}) {
    final symbol = switch (money.asset) {
      'USD' || 'USDC' || 'USDT' => r'$',
      'EUR' => '€',
      'NGN' => '₦',
      _ => '',
    };
    final digits = money.abs().toDecimalString();
    final parts = digits.split('.');
    final whole = parts.first.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    final body = parts.length > 1 ? '$whole.${parts[1]}' : whole;
    final sign = money.isNegative ? '-' : (showSign && !money.isZero ? '+' : '');
    return symbol.isEmpty ? '$sign$body ${money.asset}' : '$sign$symbol$body';
  }

  @override
  Widget build(BuildContext context) {
    final base = (style ?? DefaultTextStyle.of(context).style).copyWith(fontFeatures: KastType.tabular);
    return Semantics(
      label: hidden ? 'Balance hidden' : format(money),
      excludeSemantics: true,
      child: Text(hidden ? '••••••' : format(money, showSign: showSign), style: base),
    );
  }
}

extension on Money {
  Money abs() => isNegative ? -this : this;
}
