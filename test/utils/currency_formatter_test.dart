
import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/core/money/money.dart';
import 'package:wafferly/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter.formatMoney', () {
    test('formats grouped integer and fractional amount', () {
      final result = CurrencyFormatter.formatMoney(
        Money.parse('125450.75'),
        'EGP',
        locale: 'en_US',
      );

      expect(result, '125,450.75 EGP');
    });

    test('preserves very small fractional amounts', () {
      final result = CurrencyFormatter.formatMoney(
        Money.parse('0.01'),
        'EGP',
        locale: 'en_US',
      );

      expect(result, '0.01 EGP');
    });

    test('formats large integer amounts', () {
      final result = CurrencyFormatter.formatMoney(
        Money.parse('1000000'),
        'EGP',
        locale: 'en_US',
      );

      expect(result, '1,000,000 EGP');
    });

    test('preserves meaningful fractional digits without rounding', () {
      final result = CurrencyFormatter.formatMoney(
        Money.parse('125.5000'),
        'EGP',
        locale: 'en_US',
      );

      expect(result, '125.5 EGP');
    });

    test('formats negative amounts', () {
      final result = CurrencyFormatter.formatMoney(
        Money.parse('-25.75'),
        'USD',
        locale: 'en_US',
      );

      expect(result, '-25.75 USD');
    });

    test('uses locale-specific grouping and decimal separators', () {
      final result = CurrencyFormatter.formatMoney(
        Money.parse('1234567.89'),
        'EUR',
        locale: 'de_DE',
      );

      expect(result, '1.234.567,89 EUR');
    });

test('formats Arabic locale digits and separators', () {
  final result = CurrencyFormatter.formatMoney(
    Money.parse('1234567.89'),
    'EGP',
    locale: 'ar_EG',
  );

  expect(result, '١٬٢٣٤٬٥٦٧٫٨٩ EGP');
});

  });
}