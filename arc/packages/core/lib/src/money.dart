import 'package:equatable/equatable.dart';

final class Money extends Equatable implements Comparable<Money> {
  const Money(this.minorUnits, this.asset, {this.decimals = 6});

  const Money.usd(int micros) : this(micros, 'USD');

  factory Money.fromJson(Map<String, Object?> json) => Money(json['amount']! as int, json['asset']! as String);

  factory Money.parse(String input, String asset, {int decimals = 6}) {
    final text = input.trim();
    final match = RegExp(r'^(-)?(\d+)(?:\.(\d+))?$').firstMatch(text);
    if (match == null) throw FormatException('Not an amount', input);
    final fraction = match.group(3) ?? '';
    if (fraction.length > decimals) {
      throw FormatException('More than $decimals decimal places', input);
    }
    final units = int.parse(match.group(2)! + fraction.padRight(decimals, '0'));
    return Money(match.group(1) == null ? units : -units, asset, decimals: decimals);
  }

  final int minorUnits;
  final String asset;
  final int decimals;

  bool get isNegative => minorUnits < 0;
  bool get isZero => minorUnits == 0;

  Money operator +(Money other) => Money(minorUnits + _same(other).minorUnits, asset, decimals: decimals);
  Money operator -(Money other) => Money(minorUnits - _same(other).minorUnits, asset, decimals: decimals);
  Money operator -() => Money(-minorUnits, asset, decimals: decimals);

  String toDecimalString({int fractionDigits = 2}) {
    assert(fractionDigits <= decimals, 'Cannot show more digits than the asset has');
    final abs = minorUnits.abs();
    final unit = _pow10(decimals);
    final whole = abs ~/ unit;
    final fraction = (abs % unit).toString().padLeft(decimals, '0').substring(0, fractionDigits);
    final sign = isNegative ? '-' : '';
    return fractionDigits == 0 ? '$sign$whole' : '$sign$whole.$fraction';
  }

  Map<String, Object?> toJson() => {'amount': minorUnits, 'asset': asset};

  Money _same(Money other) {
    if (other.asset != asset || other.decimals != decimals) {
      throw ArgumentError('Cannot mix $asset and ${other.asset}');
    }
    return other;
  }

  static int _pow10(int n) {
    var result = 1;
    for (var i = 0; i < n; i++) {
      result *= 10;
    }
    return result;
  }

  @override
  int compareTo(Money other) => minorUnits.compareTo(_same(other).minorUnits);

  @override
  List<Object?> get props => [minorUnits, asset, decimals];

  @override
  String toString() => '${toDecimalString()} $asset';
}
