
import 'package:equatable/equatable.dart';

/// Decimal-safe money representation.
///
/// All monetary amounts are stored as integer minor units (e.g. cents for USD,
/// cents for ETB) to avoid floating-point rounding errors. Never use `double`
/// for financial accounting calculations.
class Money extends Equatable {
  /// The amount in minor units (integer). Can be negative.
  final int minorUnits;

  /// The ISO 4217 currency code (e.g. 'ETB', 'USD', 'EUR', 'GBP').
  final String currencyCode;

  /// Number of minor units per major unit (e.g. 100 for ETB/USD).
  /// Most currencies use 100; some (e.g. JPY) use 1. Default is 100.
  final int minorUnitsPerMajorUnit;

  const Money({
    required this.minorUnits,
    required this.currencyCode,
    this.minorUnitsPerMajorUnit = 100,
  });

  /// Create a [Money] from a major-unit amount (e.g. 25000.50 ETB).
  ///
  /// The [amount] is rounded to the nearest minor unit.
  factory Money.fromMajor(double amount, String currencyCode,
      {int minorUnitsPerMajorUnit = 100}) {
    return Money(
      minorUnits: (amount * minorUnitsPerMajorUnit).round(),
      currencyCode: currencyCode,
      minorUnitsPerMajorUnit: minorUnitsPerMajorUnit,
    );
  }

  /// Create a [Money] from minor units directly.
  factory Money.fromMinor(int minorUnits, String currencyCode,
      {int minorUnitsPerMajorUnit = 100}) {
    return Money(
      minorUnits: minorUnits,
      currencyCode: currencyCode,
      minorUnitsPerMajorUnit: minorUnitsPerMajorUnit,
    );
  }

  /// The amount expressed in major units as a double (for display only).
  double get inMajorUnit =>
      minorUnits / minorUnitsPerMajorUnit;

  /// Whether this amount is negative.
  bool get isNegative => minorUnits < 0;

  /// Whether this amount is zero.
  bool get isZero => minorUnits == 0;

  /// Whether this amount is positive.
  bool get isPositive => minorUnits > 0;

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(
      minorUnits: minorUnits + other.minorUnits,
      currencyCode: currencyCode,
      minorUnitsPerMajorUnit: minorUnitsPerMajorUnit,
    );
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(
      minorUnits: minorUnits - other.minorUnits,
      currencyCode: currencyCode,
      minorUnitsPerMajorUnit: minorUnitsPerMajorUnit,
    );
  }

  /// Multiply by a scalar (integer). Used for percentage-based calculations.
  Money operator *(int scalar) {
    return Money(
      minorUnits: minorUnits * scalar,
      currencyCode: currencyCode,
      minorUnitsPerMajorUnit: minorUnitsPerMajorUnit,
    );
  }

  /// Divide by an integer divisor, rounding to nearest minor unit.
  Money operator /(int divisor) {
    if (divisor == 0) {
      throw ArgumentError('Cannot divide money by zero.');
    }
    return Money(
      minorUnits: (minorUnits / divisor).round(),
      currencyCode: currencyCode,
      minorUnitsPerMajorUnit: minorUnitsPerMajorUnit,
    );
  }

  /// Calculate a percentage of this money (e.g. 20% of salary).
  Money percent(int percent) {
    return Money(
      minorUnits: (minorUnits * percent / 100).round(),
      currencyCode: currencyCode,
      minorUnitsPerMajorUnit: minorUnitsPerMajorUnit,
    );
  }

  int compareTo(Money other) {
    _assertSameCurrency(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money &&
          runtimeType == other.runtimeType &&
          minorUnits == other.minorUnits &&
          currencyCode == other.currencyCode;

  @override
  int get hashCode =>
      minorUnits.hashCode ^ currencyCode.hashCode ^ minorUnitsPerMajorUnit.hashCode;

  void _assertSameCurrency(Money other) {
    if (currencyCode != other.currencyCode) {
      throw ArgumentError(
          'Cannot operate on money with different currencies ($currencyCode vs ${other.currencyCode}).');
    }
  }

  /// Format as a display string using the given [symbol] and [fractionDigits].
  /// Major units are grouped with thousands separators, e.g. "25,000.00".
  String toDisplayString({String symbol = '', int fractionDigits = 2}) {
    final negative = minorUnits < 0;
    final absMinor = minorUnits.abs();
    final major = absMinor ~/ minorUnitsPerMajorUnit;
    final minor = absMinor % minorUnitsPerMajorUnit;
    final minorStr = minor.toString().padLeft(fractionDigits, '0');
    final sign = negative ? '-' : '';
    return '$sign$symbol${_groupDigits(major)}${_fractionSeparator(minorStr, fractionDigits)}';
  }

  static String _groupDigits(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String _fractionSeparator(String minorStr, int fractionDigits) {
    if (fractionDigits <= 0) return '';
    return '.$minorStr';
  }

  @override
  List<Object?> get props => [minorUnits, currencyCode, minorUnitsPerMajorUnit];

  @override
  String toString() => 'Money($minorUnits $currencyCode)';
}

/// Well-known currency metadata.
class CurrencyInfo {
  final String code;
  final String name;
  final String symbol;
  final int minorUnitsPerMajorUnit;

  const CurrencyInfo({
    required this.code,
    required this.name,
    required this.symbol,
    this.minorUnitsPerMajorUnit = 100,
  });
}

/// Supported currencies. ETB is the suggested initial currency but is never
/// hardcoded as the only currency throughout the application.
class AppCurrencies {
  static const etb = CurrencyInfo(
    code: 'ETB',
    name: 'Ethiopian Birr',
    symbol: 'Br',
    minorUnitsPerMajorUnit: 100,
  );
  static const usd = CurrencyInfo(
    code: 'USD',
    name: 'US Dollar',
    symbol: '\$',
    minorUnitsPerMajorUnit: 100,
  );
  static const eur = CurrencyInfo(
    code: 'EUR',
    name: 'Euro',
    symbol: '\u20AC',
    minorUnitsPerMajorUnit: 100,
  );
  static const gbp = CurrencyInfo(
    code: 'GBP',
    name: 'British Pound',
    symbol: '\u00A3',
    minorUnitsPerMajorUnit: 100,
  );

  static const List<CurrencyInfo> all = [etb, usd, eur, gbp];

  static CurrencyInfo byCode(String code) {
    try {
      return all.firstWhere((c) => c.code == code);
    } on StateError {
      return etb;
    }
  }

  /// The suggested initial currency (ETB).
  static CurrencyInfo get initial => etb;
}

