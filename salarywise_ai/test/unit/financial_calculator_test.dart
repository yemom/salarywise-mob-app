import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/features/dashboard/domain/financial_calculator.dart';

// Test data builders.
IncomeData income(int amount, {DateTime? date, String type = 'salary'}) {
  return IncomeData(
    id: 1,
    title: 'Income',
    amount: amount,
    category: 'Salary',
    date: date ?? DateTime(2026, 12, 1),
    incomeType: type,
    status: 'received',
    createdAt: DateTime(2026, 12, 1),
  );
}

Expense expense(int amount, int categoryId, {DateTime? date}) {
  return Expense(
    id: 1,
    title: 'Expense',
    amount: amount,
    categoryId: categoryId,
    date: date ?? DateTime(2026, 12, 5),
    paymentMethod: 'cash',
    isRecurring: false,
    createdAt: DateTime(2026, 12, 5),
  );
}

ExpenseCategory category(int id, String name) {
  return ExpenseCategory(
    id: id,
    name: name,
    categoryType: 'expense',
    color: '#000000',
    icon: 'receipt',
    isDefault: true,
  );
}

Saving saving(int amount, {DateTime? date}) {
  return Saving(
    id: 1,
    amount: amount,
    date: date ?? DateTime(2026, 12, 10),
    savingsType: 'manual',
    createdAt: DateTime(2026, 12, 10),
  );
}

void main() {
  final start = DateTime(2026, 12, 1);
  final end = DateTime(2026, 12, 31);
  final now = DateTime(2026, 12, 15);

  group('FinancialCalculator.summarize', () {
    test('available balance = income - expenses - savings', () {
      final summary = FinancialCalculator.summarize(
        income: [income(2500000)],
        expenses: [expense(400000, 1)],
        savings: [saving(100000)],
        categories: [category(1, 'Food and groceries')],
        periodStart: start,
        periodEnd: end,
        currency: 'ETB',
        monthlySavingsTarget: 500000,
        now: now,
      );
      // 25000 - 4000 - 1000 = 20000 ETB
      expect(summary.availableBalance.minorUnits, 2000000);
      expect(summary.totalIncome.minorUnits, 2500000);
      expect(summary.totalExpenses.minorUnits, 400000);
      expect(summary.allocatedSavings.minorUnits, 100000);
    });

    test('savings transfers are not counted as expenses', () {
      final summary = FinancialCalculator.summarize(
        income: [income(1000000)],
        expenses: const [],
        savings: [saving(300000)],
        categories: const [],
        periodStart: start,
        periodEnd: end,
        currency: 'ETB',
        monthlySavingsTarget: 300000,
        now: now,
      );
      expect(summary.totalExpenses.minorUnits, 0);
      expect(summary.availableBalance.minorUnits, 700000);
      expect(summary.savingsProgressPercent, 100);
    });

    test('configured salary counts when no salary record exists', () {
      final summary = FinancialCalculator.summarize(
        income: const [],
        expenses: const [],
        savings: const [],
        categories: const [],
        periodStart: start,
        periodEnd: end,
        currency: 'ETB',
        monthlySavingsTarget: 0,
        now: now,
        configuredSalaryMinor: 2500000,
      );
      expect(summary.totalIncome.minorUnits, 2500000);
    });

    test('configured salary does not double count a recorded salary', () {
      final summary = FinancialCalculator.summarize(
        income: [income(2500000)],
        expenses: const [],
        savings: const [],
        categories: const [],
        periodStart: start,
        periodEnd: end,
        currency: 'ETB',
        monthlySavingsTarget: 0,
        now: now,
        configuredSalaryMinor: 2500000,
      );
      expect(summary.totalIncome.minorUnits, 2500000);
    });

    test('records outside the period are excluded', () {
      final summary = FinancialCalculator.summarize(
        income: [income(2500000, date: DateTime(2026, 11, 15))],
        expenses: [expense(100000, 1, date: DateTime(2027, 1, 2))],
        savings: const [],
        categories: [category(1, 'Food')],
        periodStart: start,
        periodEnd: end,
        currency: 'ETB',
        monthlySavingsTarget: 0,
        now: now,
      );
      expect(summary.totalIncome.minorUnits, 0);
      expect(summary.totalExpenses.minorUnits, 0);
    });

    test('fixed vs variable expense separation', () {
      final summary = FinancialCalculator.summarize(
        income: [income(2500000)],
        expenses: [
          expense(500000, 1), // House rent - essential
          expense(200000, 2), // Entertainment - variable
        ],
        savings: const [],
        categories: [
          category(1, 'House rent'),
          category(2, 'Entertainment'),
        ],
        periodStart: start,
        periodEnd: end,
        currency: 'ETB',
        monthlySavingsTarget: 0,
        now: now,
      );
      expect(summary.fixedExpenses.minorUnits, 500000);
      expect(summary.variableExpenses.minorUnits, 200000);
    });
  });

  group('FinancialCalculator.assessHealth', () {
    FinancialHealthStatus assess(int income, int expenses) {
      return FinancialCalculator.assessHealth(
        totalIncomeMinor: income,
        totalExpensesMinor: expenses,
        allocatedSavingsMinor: (income * 0.2).round(),
        monthlySavingsTarget: (income * 0.2).round(),
        daysElapsed: 10,
        daysInPeriod: 30,
        fixedExpensesMinor: (income * 0.3).round(),
      );
    }

    test('low spending is excellent', () {
      expect(assess(1000000, 200000), FinancialHealthStatus.excellent);
    });

    test('overspending is critical', () {
      expect(assess(1000000, 1100000), FinancialHealthStatus.critical);
    });

    test('near-limit spending is warning', () {
      expect(assess(1000000, 960000), FinancialHealthStatus.warning);
    });

    test('no income with expenses is warning', () {
      final status = FinancialCalculator.assessHealth(
        totalIncomeMinor: 0,
        totalExpensesMinor: 10000,
        allocatedSavingsMinor: 0,
        monthlySavingsTarget: 0,
        daysElapsed: 10,
        daysInPeriod: 30,
        fixedExpensesMinor: 0,
      );
      expect(status, FinancialHealthStatus.warning);
    });
  });
}
