import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/utils/money.dart';

void main() {
  group('Money', () {
    test('uses integer minor units (no floating point drift)', () {
      // 0.1 + 0.2 must be exactly 0.30, unlike doubles.
      final a = Money.fromMajor(0.1, 'ETB');
      final b = Money.fromMajor(0.2, 'ETB');
      final sum = a + b;
      expect(sum.minorUnits, 30);
      expect(sum.toDisplayString(), '0.30');
    });

    test('adds and subtracts amounts', () {
      const salary = Money(minorUnits: 2500000, currencyCode: 'ETB'); // 25,000.00
      const expenses = Money(minorUnits: 1600000, currencyCode: 'ETB'); // 16,000.00
      final balance = salary - expenses;
      expect(balance.minorUnits, 900000);
      expect(balance.toDisplayString(symbol: 'Br '), 'Br 9,000.00');    });

    test('handles negative balances', () {
      const income = Money(minorUnits: 100000, currencyCode: 'ETB');
      const expenses = Money(minorUnits: 150000, currencyCode: 'ETB');
      final balance = income - expenses;
      expect(balance.isNegative, isTrue);
      expect(balance.toDisplayString(), '-500.00');
    });

    test('computes percentages for budgeting', () {
      const salary = Money(minorUnits: 2500000, currencyCode: 'ETB');
      expect(salary.percent(20).minorUnits, 500000); // 20% savings
      expect(salary.percent(50).minorUnits, 1250000); // 50% needs
      expect(salary.percent(30).minorUnits, 750000); // 30% wants
    });

    test('rejects operations across different currencies', () {
      const etb = Money(minorUnits: 100, currencyCode: 'ETB');
      const usd = Money(minorUnits: 100, currencyCode: 'USD');
      expect(() => etb + usd, throwsArgumentError);
    });

    test('rounds division to the nearest minor unit', () {
      const amount = Money(minorUnits: 1000, currencyCode: 'ETB');
      expect((amount / 3).minorUnits, 333);
      expect(() => amount / 0, throwsArgumentError);
    });
  });

  group('Currencies', () {
    test('ETB is the suggested initial currency', () {
      expect(AppCurrencies.initial.code, 'ETB');
    });

    test('unknown currency falls back to ETB', () {
      expect(AppCurrencies.byCode('XYZ').code, 'ETB');
    });

    test('all currencies use 100 minor units per major unit', () {
      for (final currency in AppCurrencies.all) {
        expect(currency.minorUnitsPerMajorUnit, 100);
      }
    });
  });
}
