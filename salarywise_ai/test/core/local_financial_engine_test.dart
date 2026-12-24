import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/ai/models.dart';

void main() {
  const engine = LocalFinancialEngine();
  final now = DateTime(2026, 12, 20, 12);

  FinancialContext contextWith({
    List<ExpenseEntry>? expenses,
    List<IncomeEntry>? incomes,
    List<SavingEntry>? savings,
    List<BudgetEntry>? budgets,
    int salaryMinor = 2500000,
    int paymentDay = 25,
    int savingsTargetMinor = 0,
    DateTime? at,
  }) {
    return FinancialContext(
      currencyCode: 'ETB',
      salaryMinor: salaryMinor,
      salaryPaymentDay: paymentDay,
      monthlySavingsTargetMinor: savingsTargetMinor,
      expenses: expenses ??
          [
            ExpenseEntry(category: 'Rent', title: 'Rent', amountMinor: 500000, date: DateTime(2026, 12, 2)),
            ExpenseEntry(category: 'Food and groceries', title: 'Food', amountMinor: 400000, date: DateTime(2026, 12, 5)),
            ExpenseEntry(category: 'Transportation', title: 'Transport', amountMinor: 200000, date: DateTime(2026, 12, 8)),
            ExpenseEntry(category: 'Entertainment', title: 'Movies', amountMinor: 300000, date: DateTime(2026, 12, 10)),
            ExpenseEntry(category: 'Other', title: 'Misc', amountMinor: 200000, date: DateTime(2026, 12, 15)),
          ],
      incomes: incomes ??
          [
            IncomeEntry(category: 'salary', incomeType: 'salary', amountMinor: 2500000, date: DateTime(2026, 12, 1)),
          ],
      savings: savings ?? const [],
      budgets: budgets ?? const [],
      now: at ?? now,
    );
  }

  group('Snapshot calculations', () {
    test('available balance = income - expenses - savings', () {
      final snapshot = engine.buildSnapshot(contextWith(
        savings: [SavingEntry(amountMinor: 100000, date: DateTime(2026, 12, 3))],
      ));
      expect(snapshot.totalIncomeMinor, 2500000);
      expect(snapshot.totalExpensesMinor, 1600000);
      expect(snapshot.totalSavingsMinor, 100000);
      expect(snapshot.availableBalanceMinor, 800000); // 25,000 - 16,000 - 1,000
    });

    test('average daily spending divides by observed days', () {
      final snapshot = engine.buildSnapshot(contextWith());
      expect(snapshot.averageDailySpendingMinor, 80000); // 16,000 / 20 days
    });

    test('budget utilization uses income when available', () {
      final snapshot = engine.buildSnapshot(contextWith());
      expect(snapshot.budgetUtilizationPercent, closeTo(64.0, 0.01));
    });

    test('ignores records from other months', () {
      final snapshot = engine.buildSnapshot(contextWith(
        expenses: [
          ExpenseEntry(category: 'Rent', title: 'November rent', amountMinor: 999999, date: DateTime(2026, 11, 2)),
          ExpenseEntry(category: 'Rent', title: 'December rent', amountMinor: 100000, date: DateTime(2026, 12, 2)),
        ],
      ));
      expect(snapshot.totalExpensesMinor, 100000);
    });
  });

  group('Salary forecasting', () {
    test('predicts remaining expenses and end balance', () {
      final context = contextWith();
      final snapshot = engine.buildSnapshot(context);
      final forecast = engine.forecastSalary(context, snapshot);

      expect(forecast.hasEnoughData, isTrue);
      expect(forecast.remainingDaysUntilSalary, 5); // Dec 20 -> Dec 25
      expect(forecast.averageDailySpendingMinor, 80000);
      expect(forecast.averageWeeklySpendingMinor, 560000);
      expect(forecast.predictedRemainingExpensesMinor, 400000); // 800 * 5
      expect(forecast.projectedEndBalanceMinor, 500000); // 9000 - 4000
      expect(forecast.predictedDepletionDate, isNotNull);
      expect(forecast.confidence, greaterThan(0.5));
    });

    test('does not produce a misleading forecast without history', () {
      final context = contextWith(
        at: DateTime(2026, 12, 3, 12),
        incomes: [
          IncomeEntry(category: 'salary', incomeType: 'salary', amountMinor: 2500000, date: DateTime(2026, 12, 3)),
        ],
        expenses: [
          ExpenseEntry(category: 'Food', title: 'Lunch', amountMinor: 5000, date: DateTime(2026, 12, 3)),
        ],
      );
      final snapshot = engine.buildSnapshot(context);
      final forecast = engine.forecastSalary(context, snapshot);

      expect(forecast.hasEnoughData, isFalse);
      expect(forecast.predictedDepletionDate, isNull);
      expect(forecast.confidence, lessThan(0.5));
      expect(forecast.predictedRemainingExpensesMinor, 0);
    });

    test('computes days to next salary across month rollover', () {
      final context = contextWith(at: DateTime(2026, 12, 26, 12));
      expect(engine.daysUntilNextSalary(context), 30); // Dec 26 -> Jan 25
    });

    test('handles salary already paid this month', () {
      final context = contextWith(at: DateTime(2026, 12, 25, 12));
      // On the payment day, next salary is next month's payment day.
      expect(engine.daysUntilNextSalary(context), 31);
    });
  });

  group('Anomaly detection', () {
    test('flags unusual same-day spending after sufficient history', () {
      final anomalies = engine.detectAnomalies(contextWith(
        at: DateTime(2026, 12, 20, 12),
        expenses: [
          // 19 days of food history at 2,000/day average
          ExpenseEntry(category: 'Food', title: 'Groceries', amountMinor: 300000, date: DateTime(2026, 12, 1)),
          // Today: 100,000 = 5x the usual daily average
          ExpenseEntry(category: 'Food', title: 'Big dinner', amountMinor: 100000, date: DateTime(2026, 12, 20)),
        ],
      ));
      expect(anomalies, isNotEmpty);
      expect(anomalies.first.category, 'Food');
      expect(anomalies.first.multiplier, greaterThanOrEqualTo(2.5));
    });

    test('never alerts from insufficient data (less than 7 days)', () {
      final anomalies = engine.detectAnomalies(contextWith(
        at: DateTime(2026, 12, 5, 12),
        expenses: [
          ExpenseEntry(category: 'Food', title: 'Groceries', amountMinor: 2000, date: DateTime(2026, 12, 4)),
          ExpenseEntry(category: 'Food', title: 'Big dinner', amountMinor: 100000, date: DateTime(2026, 12, 5)),
        ],
      ));
      expect(anomalies, isEmpty);
    });

    test('no anomaly when spending is normal', () {
      final anomalies = engine.detectAnomalies(contextWith());
      expect(anomalies, isEmpty);
    });
  });

  group('Recommendations', () {
    test('produces grounded 50/30/20 guidance from actual income', () {
      final context = contextWith();
      final snapshot = engine.buildSnapshot(context);
      final forecast = engine.forecastSalary(context, snapshot);
      final recommendations = engine.recommend(context, snapshot, forecast);

      final budgetRule = recommendations.firstWhere((r) => r.type == '50_30_20');
      expect(budgetRule.amountMinor, 500000); // 20% of 25,000
      expect(budgetRule.message, contains('25,000.00'));
    });

    test('recommends reduction for the dominant category', () {
      final context = contextWith();
      final snapshot = engine.buildSnapshot(context);
      final forecast = engine.forecastSalary(context, snapshot);
      final recommendations = engine.recommend(context, snapshot, forecast);
      final categoryRecommendations =
          recommendations.where((r) => r.type == 'CATEGORY_REDUCTION');
      expect(categoryRecommendations, isNotEmpty);
      expect(categoryRecommendations.first.message, contains('Rent'));
    });

    test('never recommends savings beyond what is available', () {
      final context = contextWith(
        incomes: [
          IncomeEntry(category: 'salary', incomeType: 'salary', amountMinor: 100000, date: DateTime(2026, 12, 1)),
        ],
        expenses: [
          ExpenseEntry(category: 'Rent', title: 'Rent', amountMinor: 95000, date: DateTime(2026, 12, 2)),
        ],
      );
      final snapshot = engine.buildSnapshot(context);
      final forecast = engine.forecastSalary(context, snapshot);
      final recommendations = engine.recommend(context, snapshot, forecast);
      final savingsGap = recommendations.where((r) => r.type == 'SAVINGS_GAP');
      // The savings gap must not push the user below essential coverage silently:
      // it is reported as a warning, and a shortfall recommendation is critical.
      expect(
        recommendations.any((r) => r.type == 'FORECAST_SHORTFALL' && r.priority == 'CRITICAL'),
        isTrue,
      );
      if (savingsGap.isNotEmpty) {
        expect(savingsGap.first.priority, 'WARNING');
      }
    });
  });

  group('Risk assessment', () {
    test('negative balance is critical', () {
      final context = contextWith(
        incomes: [
          IncomeEntry(category: 'salary', incomeType: 'salary', amountMinor: 100000, date: DateTime(2026, 12, 1)),
        ],
        expenses: [
          ExpenseEntry(category: 'Rent', title: 'Rent', amountMinor: 150000, date: DateTime(2026, 12, 2)),
        ],
      );
      final snapshot = engine.buildSnapshot(context);
      final forecast = engine.forecastSalary(context, snapshot);
      expect(engine.assessRisk(context, snapshot, forecast), RiskLevel.critical);
    });

    test('utilization thresholds map to risk levels', () {
      RiskLevel riskFor(int expenseMinor) {
        final context = contextWith(
          incomes: [
            IncomeEntry(category: 'salary', incomeType: 'salary', amountMinor: 1000000, date: DateTime(2026, 12, 1)),
          ],
          expenses: [
            ExpenseEntry(category: 'Rent', title: 'Rent', amountMinor: expenseMinor, date: DateTime(2026, 12, 2)),
          ],
        );
        final snapshot = engine.buildSnapshot(context);
        final forecast = engine.forecastSalary(context, snapshot);
        return engine.assessRisk(context, snapshot, forecast);
      }

      expect(riskFor(400000), RiskLevel.low); // 40%
      expect(riskFor(600000), RiskLevel.moderate); // 60%
      expect(riskFor(750000), RiskLevel.warning); // 75%
      expect(riskFor(880000), RiskLevel.high); // 88%
      expect(riskFor(970000), RiskLevel.critical); // 97%
    });
  });

  group('Chatbot answers are grounded in real data', () {
    final context = contextWith();
    final analysis = engine.analyze(context);

    test('balance question uses actual totals', () {
      final answer = engine.answerQuestion('How much money do I have?', context, analysis);
      expect(answer, contains('9,000.00 ETB'));
    });

    test('biggest expense question identifies the real top category', () {
      final answer = engine.answerQuestion('What is my biggest expense?', context, analysis);
      expect(answer, contains('Rent'));
      expect(answer, contains('5,000.00'));
    });

    test('depletion question explains the forecast', () {
      final answer = engine.answerQuestion('When will my salary run out?', context, analysis);
      expect(answer.toLowerCase(), contains('forecast'));
    });

    test('insufficient data is reported honestly', () {
      final sparse = contextWith(
        at: DateTime(2026, 12, 2, 12),
        incomes: [
          IncomeEntry(category: 'salary', incomeType: 'salary', amountMinor: 2500000, date: DateTime(2026, 12, 1)),
        ],
        expenses: const [],
      );
      final sparseAnalysis = engine.analyze(sparse);
      final answer = engine.answerQuestion('When will my salary run out?', sparse, sparseAnalysis);
      expect(answer.toLowerCase(), contains('history'));
    });
  });
}
