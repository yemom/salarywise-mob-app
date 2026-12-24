import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/features/forecasting/domain/forecasting_engine.dart';

Expense expense(int amount, int categoryId, DateTime date,
    {bool recurring = false, String title = 'Expense'}) {
  return Expense(
    id: date.millisecondsSinceEpoch,
    title: title,
    amount: amount,
    categoryId: categoryId,
    date: date,
    paymentMethod: 'cash',
    isRecurring: recurring,
    createdAt: date,
  );
}

ExpenseCategory category(int id, String name) => ExpenseCategory(
      id: id,
      name: name,
      categoryType: 'expense',
      color: '#000000',
      icon: 'receipt',
      isDefault: true,
    );

void main() {
  final now = DateTime(2026, 12, 15);
  final periodStart = DateTime(2026, 12, 1);
  final periodEnd = DateTime(2026, 12, 31);

  ForecastResult run({
    required List<Expense> expenses,
    required int balance,
    List<ExpenseCategory>? categories,
  }) {
    return ForecastingEngine.forecast(
      expenses: expenses,
      categories: categories ?? [category(1, 'Food'), category(2, 'House rent')],
      availableBalanceMinor: balance,
      currency: 'ETB',
      now: now,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
  }

  group('ForecastingEngine', () {
    test('average daily spending from variable expenses', () {
      final result = run(
        expenses: [
          expense(150000, 1, DateTime(2026, 12, 5)),
          expense(150000, 1, DateTime(2026, 12, 10)),
        ],
        balance: 1000000,
      );
      // 3000 ETB over 15 observed days = 200 ETB/day
      expect(result.averageDailySpending.minorUnits, 20000);
      expect(result.averageWeeklySpending.minorUnits, 140000);
      expect(result.averageMonthlySpending.minorUnits, 600000);
    });

    test('predicted remaining expenses = daily * remaining days', () {
      final result = run(
        expenses: [expense(150000, 1, DateTime(2026, 12, 5))],
        balance: 1000000,
      );
      // 100 ETB/day * 16 remaining days = 1600 ETB
      expect(result.predictedRemainingExpenses.minorUnits, 160000);
      expect(result.remainingDays, 16);
    });

    test('handles zero spending safely', () {
      final result = run(expenses: const [], balance: 500000);
      expect(result.averageDailySpending.minorUnits, 0);
      expect(result.predictedRemainingExpenses.minorUnits, 0);
      expect(result.predictedEndOfPeriodBalance.minorUnits, 500000);
      expect(result.estimatedDepletionDate, isNull);
      expect(result.willRunOutBeforeNextSalary, isFalse);
    });

    test('insufficient history is marked preliminary with low confidence', () {
      final result = run(
        expenses: [expense(10000, 1, DateTime(2026, 12, 14))],
        balance: 500000,
      );
      expect(result.isPreliminary, isTrue);
      expect(result.confidence, ForecastConfidence.low);
    });

    test('rich history gives higher confidence', () {
      final expenses = <Expense>[
        for (var day = 1; day <= 30; day++)
          expense(5000, 1, DateTime(2026, 11, 1).add(Duration(days: day))),
      ];
      final result = run(expenses: expenses, balance: 500000);
      expect(result.confidence, ForecastConfidence.high);
      expect(result.isPreliminary, isFalse);
    });

    test('future-dated expenses are excluded from averages', () {
      final withFuture = run(
        expenses: [
          expense(150000, 1, DateTime(2026, 12, 5)),
          expense(9000000, 1, DateTime(2026, 12, 25)), // future
        ],
        balance: 1000000,
      );
      final withoutFuture = run(
        expenses: [expense(150000, 1, DateTime(2026, 12, 5))],
        balance: 1000000,
      );
      expect(withFuture.averageDailySpending.minorUnits,
          withoutFuture.averageDailySpending.minorUnits);
    });

    test('depletion date predicted when spending outpaces balance', () {
      final result = run(
        expenses: [
          for (var day = 1; day <= 14; day++)
            expense(100000, 1, DateTime(2026, 12, day)),
        ],
        balance: 100000,
      );
      expect(result.estimatedDepletionDate, isNotNull);
      expect(result.willRunOutBeforeNextSalary, isTrue);
    });

    test('recurring fixed expenses become upcoming obligations', () {
      final base = run(
        expenses: [expense(30000, 1, DateTime(2026, 12, 2))],
        balance: 1000000,
      );
      final withRecurring = run(
        expenses: [
          expense(30000, 1, DateTime(2026, 12, 2)),
          expense(500000, 2, DateTime(2026, 12, 1),
              recurring: true, title: 'House rent'),
        ],
        balance: 1000000,
      );
      // The recurring rent (not yet in the remaining period) reduces the
      // predicted end balance.
      expect(withRecurring.predictedEndOfPeriodBalance.minorUnits,
          lessThan(base.predictedEndOfPeriodBalance.minorUnits));
    });

    test('next salary date - monthly', () {
      final next = ForecastingEngine.nextSalaryDate(
        now: DateTime(2026, 12, 15),
        frequency: SalaryFrequency.monthly,
        paymentDay: 25,
      );
      expect(next, DateTime(2026, 12, 25));
    });

    test('next salary date - after payday rolls to next month', () {
      final next = ForecastingEngine.nextSalaryDate(
        now: DateTime(2026, 12, 26),
        frequency: SalaryFrequency.monthly,
        paymentDay: 25,
      );
      expect(next.month, 1);
      expect(next.year, 2027);
    });
  });
}
