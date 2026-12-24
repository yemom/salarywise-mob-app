
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/models.dart';
import '../database/salarywise_database.dart';
import '../providers/core_providers.dart';

/// Stream of all expense records.
final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(databaseProvider).watchAllExpenses();
});

/// Stream of all income records.
final incomeStreamProvider = StreamProvider<List<IncomeData>>((ref) {
  return ref.watch(databaseProvider).watchAllIncome();
});

/// Stream of all savings records.
final savingsStreamProvider = StreamProvider<List<Saving>>((ref) {
  return ref.watch(databaseProvider).watchAllSavings();
});

/// Stream of all savings goals.
final savingsGoalsStreamProvider = StreamProvider<List<SavingsGoal>>((ref) {
  return ref.watch(databaseProvider).watchAllSavingsGoals();
});

/// Stream of all budgets.
final budgetsStreamProvider = StreamProvider<List<Budget>>((ref) {
  return ref.watch(databaseProvider).watchAllBudgets();
});

/// Stream of expense categories (used to resolve category names).
final expenseCategoriesStreamProvider = StreamProvider<List<ExpenseCategory>>((ref) {
  return ref.watch(databaseProvider).watchAllExpenseCategories();
});

/// Stream of all notification records.
final notificationsStreamProvider = StreamProvider<List<AppNotification>>((ref) {
  return ref.watch(databaseProvider).watchAllNotifications();
});

/// First local user (single-user device profile).
final currentUserProvider = StreamProvider<User?>((ref) {
  return ref.watch(databaseProvider).watchAllUsers().map(
        (users) => users.isEmpty ? null : users.first,
      );
});

/// Assembles the engine input from the live local database.
final financialContextProvider = Provider<AsyncValue<FinancialContext>>((ref) {
  final expenses = ref.watch(expensesStreamProvider);
  final incomes = ref.watch(incomeStreamProvider);
  final savings = ref.watch(savingsStreamProvider);
  final budgets = ref.watch(budgetsStreamProvider);
  final categories = ref.watch(expenseCategoriesStreamProvider);
  final user = ref.watch(currentUserProvider);
  final settings = ref.watch(currentSettingsProvider);
  final currency = ref.watch(currencyCodeProvider);

  if (expenses.isLoading || incomes.isLoading || savings.isLoading ||
      budgets.isLoading || categories.isLoading || user.isLoading) {
    return const AsyncLoading();
  }
  if (expenses.hasError) return AsyncError(expenses.error!, expenses.stackTrace!);
  if (incomes.hasError) return AsyncError(incomes.error!, incomes.stackTrace!);
  if (savings.hasError) return AsyncError(savings.error!, savings.stackTrace!);
  if (budgets.hasError) return AsyncError(budgets.error!, budgets.stackTrace!);
  if (categories.hasError) return AsyncError(categories.error!, categories.stackTrace!);

  final categoryNames = <int, String>{
    for (final c in categories.value ?? const <ExpenseCategory>[]) c.id: c.name,
  };
  final userRecord = user.value;
  final context = FinancialContext(
    userId: userRecord?.id,
    currencyCode: currency,
    salaryMinor: userRecord?.salaryAmount ?? 0,
    salaryPaymentDay: userRecord?.salaryPaymentDate ?? 1,
    monthlySavingsTargetMinor: settings?.monthlySavingsTarget ?? 0,
    expenses: (expenses.value ?? const <Expense>[])
        .map((e) => ExpenseEntry(
              category: categoryNames[e.categoryId] ?? 'Other',
              title: e.title,
              amountMinor: e.amount,
              date: e.date,
              recurring: e.isRecurring,
            ))
        .toList(),
    incomes: (incomes.value ?? const <IncomeData>[])
        .map((i) => IncomeEntry(
              category: i.category,
              incomeType: i.incomeType,
              amountMinor: i.amount,
              date: i.date,
              status: i.status,
            ))
        .toList(),
    savings: (savings.value ?? const <Saving>[])
        .map((s) => SavingEntry(amountMinor: s.amount, date: s.date))
        .toList(),
    budgets: (budgets.value ?? const <Budget>[])
        .map((b) => BudgetEntry(
            category: categoryNames[b.categoryId] ?? b.categoryName,
            allocatedMinor: b.allocatedAmount))
        .toList(),
    now: DateTime.now(),
  );
  return AsyncData(context);
});

/// Full local financial analysis, recomputed whenever records change.
final financialAnalysisProvider = Provider<AsyncValue<FinancialAnalysisResult>>((ref) {
  final contextAsync = ref.watch(financialContextProvider);
  final engine = ref.watch(localEngineProvider);
  return contextAsync.whenData(engine.analyze);
});
