import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/utils/formatters.dart';

void main() {
  group('Formatters.money', () {
    test('formats minor units with symbol and grouping', () {
      expect(Formatters.money(2500000, 'ETB'), 'Br 25,000.00');
      expect(Formatters.money(123456, 'USD'), '\$ 1,234.56');
    });

    test('handles negative amounts', () {
      expect(Formatters.money(-50000, 'ETB'), 'Br -500.00');
    });

    test('formats zero', () {
      expect(Formatters.money(0, 'ETB'), 'Br 0.00');
    });

    test('can omit the symbol for CSV/PDF exports', () {
      expect(Formatters.money(2500000, 'ETB', withSymbol: false), '25,000.00');
    });
  });

  group('Formatters.parseAmountToMinor', () {
    test('parses plain and grouped amounts', () {
      expect(Formatters.parseAmountToMinor('2500'), 250000);
      expect(Formatters.parseAmountToMinor('2,500.50'), 250050);
      expect(Formatters.parseAmountToMinor('0.99'), 99);
    });

    test('rejects invalid input', () {
      expect(Formatters.parseAmountToMinor(''), isNull);
      expect(Formatters.parseAmountToMinor('abc'), isNull);
      expect(Formatters.parseAmountToMinor('-10'), isNull);
      expect(Formatters.parseAmountToMinor('NaN'), isNull);
    });
  });

  group('Formatters.percent', () {
    test('computes safe percentages', () {
      expect(Formatters.percent(50, 100), 50);
      expect(Formatters.percent(10, 0), 0); // divide-by-zero guard
      expect(Formatters.percent(150, 100), 150); // over-budget is preserved
    });
  });

  group('Formatters.relativeDate', () {
    test('labels today and yesterday', () {
      final now = DateTime.now();
      expect(Formatters.relativeDate(now), 'Today');
      expect(
        Formatters.relativeDate(now.subtract(const Duration(days: 1))),
        'Yesterday',
      );
    });
  });
}
