import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/utils/money.dart';

void main() {
  group('Money - decimal-safe arithmetic', () {
    test('stores minor units exactly', () {
      final money = Money.fromMajor(25000.10, 'ETB');
      expect(money.minorUnits, 2500010);
      expect(money.inMajorUnit, closeTo(25000.10, 0.0001));
    });

    test('addition and subtraction are exact (no floating point drift)', () {
      final a = Money.fromMajor(0.10, 'USD');
      final b = Money.fromMajor(0.20, 'USD');
      expect((a + b).minorUnits, 30);
      // A double would produce 0.30000000000000004.
      expect((a + b).toDisplayString(), '0.30');
    });

    test('repeated addition stays exact', () {
      var total = Money.fromMinor(0, 'ETB');
      final item = Money.fromMajor(19.99, 'ETB');
      for (var i = 0; i < 100; i++) {
        total += item;
      }
      expect(total.minorUnits, 199900);
    });

    test('percentage of salary', () {
      final salary = Money.fromMajor(25000, 'ETB');
      expect(salary.percent(20).minorUnits, 500000); // 5000 ETB
      expect(salary.percent(50).minorUnits, 1250000);
    });

    test('division rounds to nearest minor unit', () {
      final amount = Money.fromMinor(100, 'ETB');
      expect((amount / 3).minorUnits, 33);
    });

    test('mismatched currencies throw', () {
      final etb = Money.fromMinor(100, 'ETB');
      final usd = Money.fromMinor(100, 'USD');
      expect(() => etb + usd, throwsArgumentError);
    });

    test('equality and comparison', () {
      final a = Money.fromMinor(500, 'ETB');
      final b = Money.fromMinor(500, 'ETB');
      final c = Money.fromMinor(700, 'ETB');
      expect(a, equals(b));
      expect(a.compareTo(c), lessThan(0));
      expect(a.isPositive, isTrue);
      expect((c - a).minorUnits, 200);
    });

    test('negative amounts', () {
      final money = Money.fromMinor(-150, 'ETB');
      expect(money.isNegative, isTrue);
      expect(money.toDisplayString(), '-1.50');
    });
  });
}
