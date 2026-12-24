
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../utils/money.dart';

/// Formats [Money] for display using the currency symbol and fraction digits.
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Format money with symbol, e.g. "Br 25,000.00".
  static String format(Money money) {
    final info = AppCurrencies.byCode(money.currencyCode);
    final formatter = NumberFormat('#,##0.00');
    final absValue = money.inMajorUnit.abs();
    final formatted = formatter.format(absValue);
    final sign = money.isNegative ? '-' : '';
    return '$sign${info.symbol} $formatted';
  }

  /// Format a minor-unit integer amount as currency.
  static String formatMinorUnits(int minorUnits, String currencyCode) {
    return format(Money.fromMinor(minorUnits, currencyCode));
  }

  /// Format a major-unit double as currency (for display only).
  static String formatMajor(double amount, String currencyCode) {
    return format(Money.fromMajor(amount, currencyCode));
  }

  /// Format without symbol, e.g. "25,000.00".
  static String formatPlain(Money money) {
    final formatter = NumberFormat('#,##0.00');
    final absValue = money.inMajorUnit.abs();
    final formatted = formatter.format(absValue);
    final sign = money.isNegative ? '-' : '';
    return '$sign$formatted';
  }

  /// Get the currency symbol for a code.
  static String symbolFor(String currencyCode) {
    return AppCurrencies.byCode(currencyCode).symbol;
  }
}

/// Date formatting helpers.
class AppDateFormatter {
  AppDateFormatter._();

  static final DateFormat _ymd = DateFormat('yyyy-MM-dd');
  static final DateFormat _dmy = DateFormat('dd/MM/yyyy');
  static final DateFormat _monthYear = DateFormat('MMM yyyy');
  static final DateFormat _dayMonth = DateFormat('dd MMM');
  static final DateFormat _full = DateFormat('EEEE, dd MMMM yyyy');
  static final DateFormat _time = DateFormat('hh:mm a');

  /// Format as yyyy-MM-dd (used for storage/display).
  static String ymd(DateTime date) => _ymd.format(date);

  /// Format as dd/MM/yyyy.
  static String dmy(DateTime date) => _dmy.format(date);

  /// Format as "Dec 2026".
  static String monthYear(DateTime date) => _monthYear.format(date);

  /// Format as "22 Dec".
  static String dayMonth(DateTime date) => _dayMonth.format(date);

  /// Format full date.
  static String full(DateTime date) => _full.format(date);

  /// Format time.
  static String time(DateTime date) => _time.format(date);

  /// Parse a yyyy-MM-dd string.
  static DateTime? parseYmd(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return _ymd.parseStrict(value);
    } on FormatException {
      return null;
    }
  }

  /// Start of day for a given date.
  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// End of day for a given date.
  static DateTime endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59);

  /// Start of month.
  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  /// End of month.
  static DateTime endOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0);

  /// Number of days in a month.
  static int daysInMonth(DateTime date) {
    final last = DateTime(date.year, date.month + 1, 0);
    return last.day;
  }

  /// Check if two dates are on the same day.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Days between two dates (inclusive of start, exclusive of end).
  static int daysBetween(DateTime start, DateTime end) {
    if (end.isBefore(start)) return 0;
    return end.difference(start).inDays;
  }

  /// Get the next salary payment date based on frequency and payment day.
  static DateTime nextPaymentDate(
    DateTime from, {
    required SalaryFrequency frequency,
    required int paymentDay,
  }) {
    var candidate = DateTime(from.year, from.month, paymentDay);
    // Clamp payment day to month length.
    final days = daysInMonth(from);
    candidate = DateTime(from.year, from.month, paymentDay.clamp(1, days));

    if (!candidate.isAfter(from)) {
      // Move to next period.
      switch (frequency) {
        case SalaryFrequency.monthly:
          candidate = DateTime(from.year, from.month + 1, paymentDay.clamp(1, daysInMonth(DateTime(from.year, from.month + 1))));
          break;
        case SalaryFrequency.weekly:
          candidate = from.add(const Duration(days: 7));
          break;
        case SalaryFrequency.biweekly:
          candidate = from.add(const Duration(days: 14));
          break;
        case SalaryFrequency.custom:
          candidate = DateTime(from.year, from.month + 1, paymentDay.clamp(1, daysInMonth(DateTime(from.year, from.month + 1))));
          break;
      }
    }
    return candidate;
  }
}

