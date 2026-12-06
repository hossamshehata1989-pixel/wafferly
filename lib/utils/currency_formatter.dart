
import 'package:intl/intl.dart';

import '../core/money/money.dart';

class CurrencyFormatter {
  /// Existing whole-unit formatting, kept for screens that intentionally omit
  /// fractional units.
  static String format(double amount, String currencyCode) {
    final formatter = NumberFormat('#,###');
    final formatted = formatter.format(amount.toInt());
    return '$formatted $currencyCode';
  }

  /// Precise display for financial reports where fractional units matter.
  static String formatPrecise(double amount, String currencyCode) {
    final formatter = NumberFormat('#,##0.##');
    return '${formatter.format(amount)} $currencyCode';
  }

  /// Formats Money without converting it to double.
  /// Preserves all meaningful fractional digits and applies locale separators.
  static String formatMoney(
    Money amount,
    String currencyCode, {
    String? locale,
  }) {
    final numberFormat = NumberFormat.decimalPattern(locale);
    final symbols = numberFormat.symbols;

    final raw = amount.toString();
    final isNegative = raw.startsWith('-');
    final unsigned = isNegative ? raw.substring(1) : raw;

    final parts = unsigned.split('.');
    final integerPart = parts.first.isEmpty ? '0' : parts.first;
    final fractionPart = parts.length > 1 ? parts[1] : '';

    // Derive locale grouping sizes (supports both 3-3 and 3-2 patterns).
    final sampleGroups = numberFormat
        .format(123456789)
        .split(symbols.GROUP_SEP);

    var groupedInteger = integerPart;

    if (sampleGroups.length > 1) {
      final primaryGroupSize = sampleGroups.last.length;
      final secondaryGroupSize = sampleGroups.length > 2
          ? sampleGroups[sampleGroups.length - 2].length
          : primaryGroupSize;

      final groups = <String>[];
      var end = integerPart.length;
      var groupSize = primaryGroupSize;

      while (end > 0) {
        final start = end > groupSize ? end - groupSize : 0;
        groups.add(integerPart.substring(start, end));
        end = start;
        groupSize = secondaryGroupSize;
      }

      groupedInteger = groups.reversed.join(symbols.GROUP_SEP);
    }

    final localizedInteger = _localizeDigits(
      groupedInteger,
      symbols.ZERO_DIGIT,
    );

    final localizedFraction = _localizeDigits(
      fractionPart,
      symbols.ZERO_DIGIT,
    );

    final sign = isNegative ? symbols.MINUS_SIGN : '';
    final decimalPart = fractionPart.isEmpty
        ? ''
        : '${symbols.DECIMAL_SEP}$localizedFraction';

    return '$sign$localizedInteger$decimalPart $currencyCode';
  }

  static String _localizeDigits(String value, String zeroDigit) {
    final zeroCode = zeroDigit.codeUnitAt(0);
    final result = StringBuffer();

    for (final character in value.split('')) {
      final code = character.codeUnitAt(0);

      if (code >= 48 && code <= 57) {
        result.write(String.fromCharCode(zeroCode + code - 48));
      } else {
        result.write(character);
      }
    }

    return result.toString();
  }
}
