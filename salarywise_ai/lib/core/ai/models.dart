
/// Domain models for the local financial intelligence engine.
///
/// All monetary values are integer minor units (e.g. cents) - never doubles -
/// so the same decimal-safe arithmetic is used offline and online.
library;

/// A recorded expense used as analysis input.
class ExpenseEntry {
  final String category;
  final String title;
  final int amountMinor;
  final DateTime date;
  final bool recurring;

  const ExpenseEntry({
    required this.category,
    required this.title,
    required this.amountMinor,
    required this.date,
    this.recurring = false,
  });
}

/// A recorded income used as analysis input.
class IncomeEntry {
  final String category;
  final String incomeType;
  final int amountMinor;
  final DateTime date;
  final String status;

  const IncomeEntry({
    required this.category,
    required this.incomeType,
    required this.amountMinor,
    required this.date,
    this.status = 'received',
  });
}

/// A savings contribution or withdrawal (negative amount).
class SavingEntry {
  final int amountMinor;
  final DateTime date;

  const SavingEntry({required this.amountMinor, required this.date});
}

/// A budget allocation for a category.
class BudgetEntry {
  final String category;
  final int allocatedMinor;

  const BudgetEntry({required this.category, required this.allocatedMinor});
}

/// Everything the engine needs, assembled from the local database.
class FinancialContext {
  final int? userId;
  final String currencyCode;
  final int salaryMinor;
  final int salaryPaymentDay;
  final int monthlySavingsTargetMinor;
  final List<ExpenseEntry> expenses;
  final List<IncomeEntry> incomes;
  final List<SavingEntry> savings;
  final List<BudgetEntry> budgets;
  final DateTime now;

  const FinancialContext({
    this.userId,
    required this.currencyCode,
    required this.salaryMinor,
    required this.salaryPaymentDay,
    required this.monthlySavingsTargetMinor,
    required this.expenses,
    required this.incomes,
    required this.savings,
    required this.budgets,
    required this.now,
  });
}

/// Risk classification produced by the engine.
enum RiskLevel {
  low,
  moderate,
  warning,
  high,
  critical;

  String get label => switch (this) {
        RiskLevel.low => 'Low risk',
        RiskLevel.moderate => 'Moderate',
        RiskLevel.warning => 'Warning',
        RiskLevel.high => 'High risk',
        RiskLevel.critical => 'Critical',
      };
}

/// Current-month snapshot of the user's finances.
class FinancialSnapshot {
  final int totalIncomeMinor;
  final int totalExpensesMinor;
  final int totalSavingsMinor;
  final int availableBalanceMinor;
  final double budgetUtilizationPercent;
  final int averageDailySpendingMinor;
  final String currencyCode;

  const FinancialSnapshot({
    required this.totalIncomeMinor,
    required this.totalExpensesMinor,
    required this.totalSavingsMinor,
    required this.availableBalanceMinor,
    required this.budgetUtilizationPercent,
    required this.averageDailySpendingMinor,
    required this.currencyCode,
  });

  /// Remaining spendable income percentage (0..100). Returns 0 when income <= 0.
  double get remainingIncomePercent {
    if (totalIncomeMinor <= 0) return 0.0;
    return ((availableBalanceMinor / totalIncomeMinor) * 100.0).clamp(0.0, 100.0);
  }

  /// Whether remaining spendable balance is <= 10% of confirmed cycle income.
  bool get isCritical10Percent {
    if (totalIncomeMinor <= 0) return false;
    return availableBalanceMinor * 10 <= totalIncomeMinor;
  }
}

/// Salary forecasting output.
class SalaryForecast {
  final int averageDailySpendingMinor;
  final int averageWeeklySpendingMinor;
  final int predictedRemainingExpensesMinor;
  final int projectedEndBalanceMinor;
  final DateTime? predictedDepletionDate;
  final int remainingDaysUntilSalary;
  final double confidence;
  final bool hasEnoughData;

  const SalaryForecast({
    required this.averageDailySpendingMinor,
    required this.averageWeeklySpendingMinor,
    required this.predictedRemainingExpensesMinor,
    required this.projectedEndBalanceMinor,
    required this.predictedDepletionDate,
    required this.remainingDaysUntilSalary,
    required this.confidence,
    required this.hasEnoughData,
  });
}

/// A detected unusual spending pattern.
class SpendingAnomaly {
  final String category;
  final int actualMinor;
  final int expectedMinor;
  final double multiplier;
  final String message;
  final String severity;

  const SpendingAnomaly({
    required this.category,
    required this.actualMinor,
    required this.expectedMinor,
    required this.multiplier,
    required this.message,
    required this.severity,
  });
}

/// A personalized, evidence-based recommendation.
class FinancialRecommendation {
  final String type;
  final String title;
  final String message;
  final int amountMinor;
  final String priority;
  final int estimatedAnnualSavingsMinor;
  final String difficulty;
  final double confidence;

  const FinancialRecommendation({
    required this.type,
    required this.title,
    required this.message,
    required this.amountMinor,
    required this.priority,
    this.estimatedAnnualSavingsMinor = 0,
    this.difficulty = 'Moderate',
    this.confidence = 0.8,
  });
}

/// Necessity classification for an expense category.
enum ExpenseClassification {
  essential,
  adjustable,
  discretionary,
  uncertain;

  String get label => switch (this) {
        ExpenseClassification.essential => 'Essential',
        ExpenseClassification.adjustable => 'Adjustable',
        ExpenseClassification.discretionary => 'Discretionary',
        ExpenseClassification.uncertain => 'Uncertain',
      };
}

/// Per-category spending breakdown and previous-cycle comparison.
class CategoryInsight {
  final String category;
  final int totalMinor;
  final int weeklyAverageMinor;
  final int dailyAverageMinor;
  final double percentOfExpenses;
  final int previousCycleMinor;
  final double changePercent;
  final ExpenseClassification classification;

  const CategoryInsight({
    required this.category,
    required this.totalMinor,
    required this.weeklyAverageMinor,
    required this.dailyAverageMinor,
    required this.percentOfExpenses,
    required this.previousCycleMinor,
    required this.changePercent,
    required this.classification,
  });
}

/// Structured, evidence-backed financial risk item.
class FinancialRiskItem {
  final String riskName;
  final RiskLevel level;
  final int scoreContribution;
  final String evidence;
  final String affectedMetric;
  final String consequence;
  final String recommendedAction;
  final String estimatedImpact;
  final double confidence;
  final DateTime detectedAt;

  const FinancialRiskItem({
    required this.riskName,
    required this.level,
    required this.scoreContribution,
    required this.evidence,
    required this.affectedMetric,
    required this.consequence,
    required this.recommendedAction,
    required this.estimatedImpact,
    required this.confidence,
    required this.detectedAt,
  });
}

/// Full analysis result.
class FinancialAnalysisResult {
  final FinancialSnapshot snapshot;
  final SalaryForecast forecast;
  final List<SpendingAnomaly> anomalies;
  final List<FinancialRecommendation> recommendations;
  final RiskLevel riskLevel;
  final String summary;
  final int riskScore;
  final List<FinancialRiskItem> risks;
  final List<CategoryInsight> categoryInsights;
  final int essentialExpensesMinor;
  final int discretionaryExpensesMinor;
  final double savingsRatePercent;

  const FinancialAnalysisResult({
    required this.snapshot,
    required this.forecast,
    required this.anomalies,
    required this.recommendations,
    required this.riskLevel,
    required this.summary,
    this.riskScore = 0,
    this.risks = const [],
    this.categoryInsights = const [],
    this.essentialExpensesMinor = 0,
    this.discretionaryExpensesMinor = 0,
    this.savingsRatePercent = 0.0,
  });
}
