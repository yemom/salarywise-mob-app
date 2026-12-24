
import '../ai/models.dart';
import '../database/salarywise_database.dart';

/// Builds the AI engine input from the local database.
///
/// Used by both the foreground analysis runner and the background isolate, so
/// on-device and background intelligence always operate on identical rules.
class FinancialContextAssembler {
  FinancialContextAssembler._();

  static Future<FinancialContext> fromDatabase(
    SalaryWiseDatabase db, {
    DateTime? now,
  }) async {
    final users = await db.getAllUsers();
    final settingsRows = await db.getAllSettings();
    final categories = await db.getAllExpenseCategories();
    final incomes = await db.getAllIncome();
    final expenses = await db.getAllExpenses();
    final savings = await db.getAllSavings();
    final budgets = await db.getAllBudgets();

    final user = users.isEmpty ? null : users.first;
    final settings = settingsRows.isEmpty ? null : settingsRows.first;
    final categoryNames = {for (final c in categories) c.id: c.name};

    return FinancialContext(
      userId: user?.id,
      currencyCode: settings?.currency ?? user?.currency ?? 'ETB',
      salaryMinor: user?.salaryAmount ?? 0,
      salaryPaymentDay: user?.salaryPaymentDate ?? 1,
      monthlySavingsTargetMinor: settings?.monthlySavingsTarget ?? 0,
      expenses: expenses
          .map((e) => ExpenseEntry(
                category: categoryNames[e.categoryId] ?? 'Other',
                title: e.title,
                amountMinor: e.amount,
                date: e.date,
                recurring: e.isRecurring,
              ))
          .toList(),
      incomes: incomes
          .map((i) => IncomeEntry(
                category: i.category,
                incomeType: i.incomeType,
                amountMinor: i.amount,
                date: i.date,
                status: i.status,
              ))
          .toList(),
      savings: savings
          .map((s) => SavingEntry(amountMinor: s.amount, date: s.date))
          .toList(),
      budgets: budgets
          .map((b) => BudgetEntry(
              category: b.categoryName, allocatedMinor: b.allocatedAmount))
          .toList(),
      now: now ?? DateTime.now(),
    );
  }
}
