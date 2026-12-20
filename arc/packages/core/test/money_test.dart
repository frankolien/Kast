import 'package:kast_core/kast_core.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('formats micro-dollars without floats', () {
      expect(const Money.usd(12500000).toDecimalString(), '12.50');
      expect(const Money.usd(-1).toDecimalString(fractionDigits: 6), '-0.000001');
      expect(const Money.usd(1999999).toDecimalString(), '1.99');
    });

    test('parses typed amounts exactly', () {
      expect(Money.parse('12.5', 'USD'), const Money.usd(12500000));
      expect(Money.parse('0.1', 'USD') + Money.parse('0.2', 'USD'), Money.parse('0.3', 'USD'));
      expect(() => Money.parse('1.0000001', 'USD'), throwsFormatException);
      expect(() => Money.parse('abc', 'USD'), throwsFormatException);
    });

    test('refuses to mix assets', () {
      expect(() => const Money.usd(1) + const Money(1, 'NGN', decimals: 2), throwsArgumentError);
    });

    test('reads the API shape', () {
      expect(Money.fromJson(const {'amount': 40000000, 'asset': 'USD'}), const Money.usd(40000000));
    });
  });

  group('Result', () {
    test('map only touches Ok', () {
      const ok = Ok<int>(2);
      const err = Err<int>(Network());
      expect((ok.map((v) => v * 2) as Ok<int>).value, 4);
      expect((err.map((v) => v * 2) as Err<int>).failure, const Network());
    });
  });
}
