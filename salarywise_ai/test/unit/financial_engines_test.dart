import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/notifications/alert_service.dart';
import 'package:salarywise_ai/core/utils/money.dart';
import 'package:salarywise_ai/features/ai_assistant/domain/financial_intelligence_engine.dart';
import 'package:salarywise_ai/features/dashboard/domain/financial_calculator.dart';
import 'package:salarywise_ai/features/dashboard/domain/financial_summary.dart';
import 'package:salarywise_ai/features/forecasting/domain/forecasting_engine.dart';
import 'package:salarywise_ai/features/savings/domain/savings_recommendation_engine.dart';

IncomeData income(int amount, {DateTime? date}) => IncomeData(
      id: 1,
      title: 'Salary',
      amount: amount,
      category: 'Salary',
      date: date ?? DateTime(2026, 12, 1),
      incomeType: 'salary',
      status: 'received',
      createdAt: DateTime(2026, 12, 1),
    );

Expense expense(int amount, int categoryId, {DateTime? date}) => Expense(
      id: amount,
      title: 'Expense',
      amount: amount,
      categoryId: categoryId,
      date: date ?? DateTime(2026, 12, 5),
      paymentMethod: 'cash',
      isRecurring: false,
      createdAt: DateTime(2026, 12, 5),
    );

ExpenseCategory category(int id, String name) => ExpenseCategory(
      id: id,
      name: name,
      categoryType: 'expense',
      color: '#000000',
      icon: 'receipt',
      isDefault: true,
    );

FinancialSummary summary({required int incomeMinor, required int expenseMinor}) {
  return FinancialCalculator.summarize(
    income: [income(incomeMinor)],
    expenses: expenseMinor == 0 ? const [] : [expense(expenseMinor, 1)],
    savings: const [],
    categories: [category(1, 'Entertainment')],
    periodStart: DateTime(2026, 12, 1),
    periodEnd: DateTime(2026, 12, 31),
    currency: 'ETB',
    monthlySavingsTarget: (incomeMinor * 0.2).round(),
    now: DateTime(2026, 12, 15),
  );
}

ForecastResult healthyForecast() => ForecastingEngine.forecast(
      expenses: const [],
      categories: const [],
      availableBalanceMinor: 1000000,
      currency: 'ETB',
      now: DateTime(2026, 12, 15),
      periodStart: DateTime(2026, 12, 1),
      periodEnd: DateTime(2026, 12, 31),
    );

void main() {
  group('AlertService thresholds', () {
    List<FinancialAlert> evaluate(int expenseMinor,
        {ForecastResult? forecast}) {
      return AlertService.evaluate(
        summary: summary(incomeMinor: 1000000, expenseMinor: expenseMinor),
        forecast: forecast ?? healthyForecast(),
        currency: 'ETB',
        warningThreshold: 70,
        criticalThreshold: 95,
        monthlySavingsTarget: 0,
        savingsReminderEnabled: false,
      );
    }

    test('below 70% - no alert', () {
      expect(evaluate(500000), isEmpty);
    });

    test('70% - level 1 spending warning', () {
      final alerts = evaluate(700000);
      expect(alerts, hasLength(1));
      expect(alerts.first.level, 1);
      expect(alerts.first.type, NotificationType.spendingWarning);
    });

    test('85% - level 2 high spending', () {
      final alerts = evaluate(850000);
      expect(alerts.any((a) => a.level == 2), isTrue);
      expect(alerts.any((a) => a.level == 1), isFalse);
    });

    test('95% - level 3 critical', () {
      final alerts = evaluate(950000);
      expect(alerts.any((a) => a.level == 3), isTrue);
    });

    test('depletion prediction adds level 4', () {
      final risky = ForecastingEngine.forecast(
        expenses: [
          for (var day = 1; day <= 14; day++)
            expense(100000, 1, date: DateTime(2026, 12, day)),
        ],
        categories: [category(1, 'Entertainment')],
        availableBalanceMinor: 100000,
        currency: 'ETB',
        now: DateTime(2026, 12, 15),
        periodStart: DateTime(2026, 12, 1),
        periodEnd: DateTime(2026, 12, 31),
      );
      final alerts = evaluate(300000, forecast: risky);
      expect(alerts.any((a) => a.level == 4), isTrue);
    });

    test('savings reminder when target unmet', () {
      final alerts = AlertService.evaluate(
        summary: summary(incomeMinor: 1000000, expenseMinor: 100000),
        forecast: healthyForecast(),
        currency: 'ETB',
        warningThreshold: 70,
        criticalThreshold: 95,
        monthlySavingsTarget: 200000,
        savingsReminderEnabled: true,
      );
      expect(alerts.any((a) => a.level == 5), isTrue);
    });

    test('no alerts without income', () {
      final noIncome = FinancialCalculator.summarize(
        income: const [],
        expenses: [expense(10000, 1)],
        savings: const [],
        categories: [category(1, 'Food')],
        periodStart: DateTime(2026, 12, 1),
        periodEnd: DateTime(2026, 12, 31),
        currency: 'ETB',
        monthlySavingsTarget: 0,
        now: DateTime(2026, 12, 15),
      );
      final alerts = AlertService.evaluate(
        summary: noIncome,
        forecast: healthyForecast(),
        currency: 'ETB',
        warningThreshold: 70,
        criticalThreshold: 95,
        monthlySavingsTarget: 0,
        savingsReminderEnabled: false,
      );
      expect(alerts, isEmpty);
    });
  });

  group('FinancialIntelligenceEngine', () {
    FinancialAnalysisResult analyze({
      required List<IncomeData> incomes,
      required List<Expense> expenses,
    }) {
      return FinancialIntelligenceEngine.analyze(
        income: incomes,
        expenses: expenses,
        categories: [
          category(1, 'Entertainment'),
          category(2, 'Food and groceries'),
        ],
        savings: const [],
        currency: 'ETB',
        now: DateTime(2026, 12, 15),
        periodStart: DateTime(2026, 12, 1),
        periodEnd: DateTime(2026, 12, 31),
        monthlySavingsTarget: 500000,
      );
    }

    test('summary contains real income and expenses', () {
      final result = analyze(
        incomes: [income(2500000)],
        expenses: [expense(1600000, 1)],
      );
      expect(result.totalIncome, 2500000);
      expect(result.totalExpenses, 1600000);
      expect(result.availableBalance, 900000);
      expect(result.summary, contains('25,000'));
      expect(result.summary, contains('16,000'));
    });

    test('top category insight is the largest', () {
      final result = analyze(
        incomes: [income(2500000)],
        expenses: [
          expense(400000, 2), // food 4000
          expense(300000, 1), // entertainment 3000
        ],
      );
      expect(result.categorySpending['Food and groceries'], 400000);
      expect(result.categorySpending['Entertainment'], 300000);
      final top = result.insights.firstWhere((i) => i.kind == 'topCategory');
      expect(top.message, contains('Food and groceries'));
    });

    test('month comparison uses previous month data', () {
      final result = analyze(
        incomes: [income(2500000)],
        expenses: [
          expense(1600000, 1),
          expense(800000, 1, date: DateTime(2026, 11, 10)),
        ],
      );
      expect(result.comparison.previousExpenses, 800000);
      expect(result.comparison.currentExpenses, 1600000);
      expect(result.comparison.expenseChangePercent, 100);
    });

    test('empty records produce a helpful summary without inventing data', () {
      final result = analyze(incomes: const [], expenses: const []);
      expect(result.totalIncome, 0);
      expect(result.totalExpenses, 0);
      expect(result.summary, contains('No financial records'));
      expect(result.categorySpending, isEmpty);
    });
  });

  group('SavingsRecommendationEngine', () {
    List<SavingsRecommendation> recommend({
      required int incomeMinor,
      required int essentialMinor,
    }) {
      return SavingsRecommendationEngine.recommend(
        income: [income(incomeMinor)],
        expenses: [expense(essentialMinor, 1)],
        savings: const [],
        categories: [category(1, 'House rent')],
        goals: const [],
        currency: 'ETB',
        now: DateTime(2026, 12, 15),
        monthlySavingsTarget: (incomeMinor * 0.2).round(),
      );
    }

    test('never recommends saving money needed for essentials', () {
      // Income 10000, essentials 9000 -> responsible max is 1000.
      final recs = recommend(incomeMinor: 1000000, essentialMinor: 900000);
      final fixed =
          recs.firstWhere((r) => r.strategy == 'fixed');
      expect(fixed.amount.minorUnits, lessThanOrEqualTo(100000));
    });

    test('includes 50/30/20, fixed, daily, weekly and emergency strategies', () {
      final recs = recommend(incomeMinor: 2500000, essentialMinor: 1000000);
      final strategies = recs.map((r) => r.strategy).toSet();
      expect(strategies, contains('50/30/20'));
      expect(strategies, contains('fixed'));
      expect(strategies, contains('daily'));
      expect(strategies, contains('weekly'));
      expect(strategies, contains('emergency'));
    });

    test('no recommendations without income', () {
      final recs = SavingsRecommendationEngine.recommend(
        income: const [],
        expenses: const [],
        savings: const [],
        categories: const [],
        goals: const [],
        currency: 'ETB',
        now: DateTime(2026, 12, 15),
        monthlySavingsTarget: 0,
      );
      expect(recs, isEmpty);
    });

    test('every recommendation carries an explanation', () {
      final recs = recommend(incomeMinor: 2500000, essentialMinor: 1000000);
      for (final rec in recs) {
        expect(rec.explanation, isNotEmpty);
      }
    });
  });

  group('Money display', () {
    test('ETB formatting groups thousands', () {
      expect(Money.fromMinor(2500000, 'ETB').toDisplayString(), '25,000.00');
    });
  });
}
