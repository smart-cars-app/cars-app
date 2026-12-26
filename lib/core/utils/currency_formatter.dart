import 'package:intl/intl.dart';

/// Saudi Riyal (SAR / ر.س) currency formatting helpers.
abstract final class CurrencyFormatter {
  static final NumberFormat _wholeNumberFormat = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _decimalNumberFormat = NumberFormat(
    '#,##0.00',
    'en_US',
  );

  /// Currency symbol in Arabic.
  static const String sarSymbol = 'ر.س';

  /// Formats a numeric amount into Saudi Riyal with thousands separators.
  ///
  /// Example: `formatSar(145000)` -> `'145,000 ر.س'`.
  static String formatSar(num amount, {bool includeDecimals = false}) {
    final formatted = includeDecimals
        ? _decimalNumberFormat.format(amount)
        : _wholeNumberFormat.format(amount.round());
    return '$formatted $sarSymbol';
  }

  /// Formats a monthly financing installment in SAR.
  ///
  /// Example: `formatMonthlySar(2150)` -> `'2,150 ر.س / شهرياً'`.
  static String formatMonthlySar(num monthlyAmount) {
    return '${formatSar(monthlyAmount)} / شهرياً';
  }

  /// Formats a mileage value in kilometers.
  ///
  /// Example: `formatMileage(18500)` -> `'18,500 كم'`.
  static String formatMileage(int kilometers) {
    if (kilometers <= 0) {
      return '0 كم (أصفار)';
    }
    return '${_wholeNumberFormat.format(kilometers)} كم';
  }
}

/// Top-level convenience function matching `formatSar(145000)` -> `145,000 ر.س`.
String formatSar(num amount, {bool includeDecimals = false}) {
  return CurrencyFormatter.formatSar(
    amount,
    includeDecimals: includeDecimals,
  );
}
