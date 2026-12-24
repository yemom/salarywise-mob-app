import 'package:intl/intl.dart';
import 'package:salarywise_ai/core/utils/money.dart';

/// Shared display formatters for monetary amounts and dates.
class Formatters {
  Formatters._();

  static final DateFormat _shortDate = DateFormat('dd MMM');
  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final DateFormat _monthYear = DateFormat('MMM yyyy');

  /// Format a minor-unit amount with grouping, e.g. "25,000.00".
  /// When [withSymbol] is true the currency symbol is prefixed, e.g.
  /// "Br 25,000.00".
  static String money(int minorUnits, String currencyCode,
      {bool withSymbol = true}) {
    final display = Money.fromMinor(minorUnits, currencyCode)
        .toDisplayString(fractionDigits: 2);
    if (!withSymbol) return display;
    return '${AppCurrencies.byCode(currencyCode).symbol} $display';
  }

  /// Format with a currency symbol prefix, e.g. "Br 25,000.00".
  static String moneyWithSymbol(
      int minorUnits, String currencyCode, String symbol) {
    return Money.fromMinor(minorUnits, currencyCode)
        .toDisplayString(symbol: '$symbol ', fractionDigits: 2);
  }

  /// Format a percentage of a total (0-100), guarding against divide-by-zero.
  static int percent(int part, int total) {
    if (total <= 0) return 0;
    return ((part / total) * 100).round().clamp(0, 999);
  }

  /// Short date, e.g. "22 Dec".
  static String shortDate(DateTime date) => _shortDate.format(date);

  /// Full date, e.g. "22/12/2026".
  static String date(DateTime date) => _date.format(date);

  /// Month and year, e.g. "Dec 2026".
  static String monthYear(DateTime date) => _monthYear.format(date);

  /// Human-friendly relative date: Today / Yesterday / "N days ago".
  static String relativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff > 1 && diff < 7) return '$diff days ago';
    return _date.format(date);
  }

  /// Parse a user-entered amount (e.g. "1,234.56") into integer minor units.
  /// Returns null when the input is not a valid non-negative amount.
  static int? parseAmountToMinor(String input) {
    final cleaned = input.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || value.isNaN || value.isInfinite || value < 0) {
      return null;
    }
    return (value * 100).round();
  }
}
