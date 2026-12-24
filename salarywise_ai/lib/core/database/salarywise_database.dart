import 'package:drift/drift.dart';

import 'connection/connection.dart';

import 'tables/users_table.dart';
import 'tables/income_table.dart';
import 'tables/expenses_table.dart';
import 'tables/expense_categories_table.dart';
import 'tables/savings_table.dart';
import 'tables/savings_goals_table.dart';
import 'tables/budgets_table.dart';
import 'tables/financial_analysis_table.dart';
import 'tables/notifications_table.dart';
import 'tables/settings_table.dart';
import 'tables/pending_operations_table.dart';

part 'salarywise_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Income,
    Expenses,
    ExpenseCategories,
    Savings,
    SavingsGoals,
    Budgets,
    FinancialAnalysis,
    AppNotifications,
    Settings,
    PendingOperations,
  ],
)
class SalaryWiseDatabase extends _$SalaryWiseDatabase {
  SalaryWiseDatabase(super.e);

  /// Open the database, creating the directory if necessary.
  static Future<SalaryWiseDatabase> open() async {
    return SalaryWiseDatabase(await openDatabaseConnection());
  }

  /// Open an in-memory database (used for tests).
  SalaryWiseDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(pendingOperations);
            await m.addColumn(settings, settings.monthlySavingsTarget);
          }
        },
      );

  // -------------------------------------------------------------------------
  // Users
  // -------------------------------------------------------------------------
  Future<int> insertUser(UsersCompanion user) => into(users).insert(user);

  Future<List<User>> getAllUsers() => select(users).get();

  Stream<List<User>> watchAllUsers() => select(users).watch();

  Future<User?> getUser(int id) =>
      (select(users)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<bool> updateUser(UsersCompanion user) => update(users).replace(user);
  Future<int> deleteUser(int id) =>
      (delete(users)..where((t) => t.id.equals(id))).go();

  Future<bool> hasAnyUser() async => (await select(users).get()).isNotEmpty;

  // -------------------------------------------------------------------------
  // Income
  // -------------------------------------------------------------------------
  Future<int> insertIncome(IncomeCompanion incomeEntry) =>
      into(income).insert(incomeEntry);

  Future<List<IncomeData>> getAllIncome() => select(income).get();

  Stream<List<IncomeData>> watchAllIncome() => select(income).watch();

  Future<List<IncomeData>> getIncomeByDateRange(DateTime start, DateTime end) =>
      (select(income)
        ..where((t) => t.date.isBetweenValues(start, end)))
      .get();

  Future<IncomeData?> getIncome(int id) =>
      (select(income)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> updateIncome(IncomeCompanion incomeEntry) =>
      (update(income)..where((t) => t.id.equals(incomeEntry.id.value))).write(incomeEntry);

  Future<int> deleteIncome(int id) =>
      (delete(income)..where((t) => t.id.equals(id))).go();

  /// Check whether a salary record already exists for the same payment period
  /// (same month/year) to prevent duplicates.
  Future<bool> hasSalaryForPeriod(int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    final result = await (select(income)
          ..where((t) =>
              t.incomeType.equals('salary') &
              t.date.isBetweenValues(start, end)))
        .get();
    return result.isNotEmpty;
  }

  // -------------------------------------------------------------------------
  // Expenses
  // -------------------------------------------------------------------------
  Future<int> insertExpense(ExpensesCompanion expense) =>
      into(expenses).insert(expense);

  Future<List<Expense>> getAllExpenses() => select(expenses).get();

  Stream<List<Expense>> watchAllExpenses() => select(expenses).watch();

  Future<List<Expense>> getExpensesByDateRange(DateTime start, DateTime end) =>
      (select(expenses)
        ..where((t) => t.date.isBetweenValues(start, end)))
      .get();

  Future<List<Expense>> getExpensesByCategory(int categoryId) =>
      (select(expenses)..where((t) => t.categoryId.equals(categoryId))).get();

  Future<Expense?> getExpense(int id) =>
      (select(expenses)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> updateExpense(ExpensesCompanion expense) =>
      (update(expenses)..where((t) => t.id.equals(expense.id.value))).write(expense);

  Future<int> deleteExpense(int id) =>
      (delete(expenses)..where((t) => t.id.equals(id))).go();

  /// Whether a recurring expense with the same title was already recorded in
  /// the given billing period (prevents double-recording).
  Future<bool> hasRecurringExpenseInPeriod(
          String title, DateTime start, DateTime end) async {
    final result = await (select(expenses)
          ..where((t) =>
              t.title.equals(title) &
              t.isRecurring.equals(true) &
              t.date.isBetweenValues(start, end)))
        .get();
    return result.isNotEmpty;
  }

  // -------------------------------------------------------------------------
  // Expense Categories
  // -------------------------------------------------------------------------
  Future<int> insertExpenseCategory(ExpenseCategoriesCompanion category) =>
      into(expenseCategories).insert(category);

  Future<List<ExpenseCategory>> getAllExpenseCategories() =>
      select(expenseCategories).get();

  Stream<List<ExpenseCategory>> watchAllExpenseCategories() =>
      select(expenseCategories).watch();

  Future<List<ExpenseCategory>> getDefaultExpenseCategories() =>
      (select(expenseCategories)..where((t) => t.isDefault.equals(true))).get();

  Future<int> updateExpenseCategory(ExpenseCategoriesCompanion category) =>
      (update(expenseCategories)..where((t) => t.id.equals(category.id.value)))
          .write(category);

  Future<int> deleteExpenseCategory(int id) =>
      (delete(expenseCategories)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Savings
  // -------------------------------------------------------------------------
  Future<int> insertSaving(SavingsCompanion saving) => into(savings).insert(saving);

  Future<List<Saving>> getAllSavings() => select(savings).get();

  Stream<List<Saving>> watchAllSavings() => select(savings).watch();

  Future<List<Saving>> getSavingsByDateRange(DateTime start, DateTime end) =>
      (select(savings)..where((t) => t.date.isBetweenValues(start, end)))
      .get();

  Future<int> deleteSaving(int id) =>
      (delete(savings)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Savings Goals
  // -------------------------------------------------------------------------
  Future<int> insertSavingsGoal(SavingsGoalsCompanion goal) =>
      into(savingsGoals).insert(goal);

  Future<List<SavingsGoal>> getAllSavingsGoals() => select(savingsGoals).get();

  Stream<List<SavingsGoal>> watchAllSavingsGoals() => select(savingsGoals).watch();

  Future<SavingsGoal?> getSavingsGoal(int id) =>
      (select(savingsGoals)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> updateSavingsGoal(SavingsGoalsCompanion goal) =>
      (update(savingsGoals)..where((t) => t.id.equals(goal.id.value)))
          .write(goal);

  Future<int> deleteSavingsGoal(int id) =>
      (delete(savingsGoals)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Budgets
  // -------------------------------------------------------------------------
  Future<int> insertBudget(BudgetsCompanion budget) => into(budgets).insert(budget);

  Future<List<Budget>> getAllBudgets() => select(budgets).get();

  Stream<List<Budget>> watchAllBudgets() => select(budgets).watch();

  Future<List<Budget>> getBudgetsByPeriod(DateTime start, DateTime end) =>
      (select(budgets)
        ..where((t) => t.periodStart.isBetweenValues(start, end)))
      .get();

  Future<int> deleteBudget(int id) =>
      (delete(budgets)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Financial Analysis
  // -------------------------------------------------------------------------
  Future<int> insertFinancialAnalysis(FinancialAnalysisCompanion analysis) =>
      into(financialAnalysis).insert(analysis);

  Future<List<FinancialAnalysi>> getAllFinancialAnalysis() =>
      select(financialAnalysis).get();

  Stream<List<FinancialAnalysi>> watchAllFinancialAnalysis() =>
      select(financialAnalysis).watch();

  Future<FinancialAnalysi?> getLatestFinancialAnalysis() =>
      (select(financialAnalysis)
            ..orderBy([(t) => OrderingTerm.desc(t.analysisDate)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<FinancialAnalysi>> getFinancialAnalysisByDateRange(
          DateTime start, DateTime end) =>
      (select(financialAnalysis)
            ..where((t) => t.analysisDate.isBetweenValues(start, end)))
          .get();

  Future<int> deleteFinancialAnalysis(int id) =>
      (delete(financialAnalysis)..where((t) => t.id.equals(id))).go();

  /// Prevent duplicate analysis records for the same period.
  Future<bool> hasAnalysisForPeriod(
          DateTime periodStart, DateTime periodEnd) async {
    final result = await (select(financialAnalysis)
          ..where((t) =>
              t.periodStart.equals(periodStart) &
              t.periodEnd.equals(periodEnd)))
        .get();
    return result.isNotEmpty;
  }

  // -------------------------------------------------------------------------
  // Notifications
  // -------------------------------------------------------------------------
  Future<int> insertAppNotification(AppNotificationsCompanion notification) =>
      into(appNotifications).insert(notification);

  Future<List<AppNotification>> getAllNotifications() =>
      select(appNotifications).get();

  Stream<List<AppNotification>> watchAllNotifications() =>
      select(appNotifications).watch();

  Future<List<AppNotification>> getUnreadNotifications() =>
      (select(appNotifications)..where((t) => t.isRead.equals(false))).get();

  Future<int> markNotificationRead(int id) {
    return (update(appNotifications)..where((t) => t.id.equals(id)))
        .write(const AppNotificationsCompanion(isRead: Value(true)));
  }

  Future<int> deleteNotification(int id) =>
      (delete(appNotifications)..where((t) => t.id.equals(id))).go();

  /// Whether an identical notification (same title + message) already exists
  /// within the last hour (prevents duplicate alerts).
  Future<bool> hasRecentDuplicateNotification(
          String title, String message, int withinMinutes) async {
    final start = DateTime.now().subtract(Duration(minutes: withinMinutes));
    final result = await (select(appNotifications)
          ..where((t) =>
              t.title.equals(title) &
              t.message.equals(message) &
              t.createdAt.isBetweenValues(start, DateTime.now())))
        .get();
    return result.isNotEmpty;
  }

  /// Whether an active (unrecovered) notification with [notificationTypeKey] exists.
  Future<bool> hasActiveNotificationType(String notificationTypeKey) async {
    final result = await (select(appNotifications)
          ..where((t) => t.notificationType.equals(notificationTypeKey)))
        .get();
    return result.isNotEmpty;
  }

  /// Marks any active notification with [notificationTypeKey] as recovered so
  /// a future threshold crossing can trigger a fresh alert.
  Future<void> markNotificationTypeRecovered(String notificationTypeKey) async {
    await (update(appNotifications)
          ..where((t) => t.notificationType.equals(notificationTypeKey)))
        .write(AppNotificationsCompanion(
      notificationType: Value('$notificationTypeKey:RECOVERED'),
    ));
  }

  // -------------------------------------------------------------------------
  // Settings
  // -------------------------------------------------------------------------
  Future<List<Setting>> getAllSettings() => select(settings).get();

  Stream<List<Setting>> watchAllSettings() => select(settings).watch();

  Future<Setting?> getSetting(int id) =>
      (select(settings)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertSetting(SettingsCompanion setting) =>
      into(settings).insert(setting);

  Future<int> updateSetting(SettingsCompanion setting) =>
      (update(settings)..where((t) => t.id.equals(setting.id.value))).write(setting);

  /// Upsert a single settings row (id = 1).
  Future<bool> upsertSettings(SettingsCompanion setting) async {
    final existing = await getAllSettings();
    if (existing.isEmpty) {
      await insertSetting(setting.copyWith(id: const Value(1)));
      return true;
    }
    await updateSetting(setting.copyWith(id: Value(existing.first.id)));
    return true;
  }

  // -------------------------------------------------------------------------
  // Pending synchronization operations
  // -------------------------------------------------------------------------
  Future<int> enqueueOperation(PendingOperationsCompanion operation) =>
      into(pendingOperations).insert(operation);

  Future<List<PendingOperation>> getPendingOperations() =>
      (select(pendingOperations)
            ..where((t) => t.status.isIn(['pending', 'error']))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Stream<List<PendingOperation>> watchPendingOperations() =>
      (select(pendingOperations)
            ..where((t) => t.status.isIn(['pending', 'error'])))
          .watch();

  Future<int> countPendingOperations() async {
    final rows = await getPendingOperations();
    return rows.length;
  }

  Future<void> updateOperationStatus(int id, String status,
      {String? errorMessage, int? serverId, int? retryCount}) async {
    await (update(pendingOperations)..where((t) => t.id.equals(id))).write(
      PendingOperationsCompanion(
        status: Value(status),
        errorMessage: Value(errorMessage),
        serverId: serverId == null ? const Value.absent() : Value(serverId),
        retryCount: retryCount == null ? const Value.absent() : Value(retryCount),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteAppliedOperations() =>
      (delete(pendingOperations)..where((t) => t.status.equals('applied'))).go();

  Future<void> clearPendingOperations() => delete(pendingOperations).go();
}

/// Convenience getters on generated data classes.
extension SavingsGoalX on SavingsGoal {
  /// Whether the goal has reached its target amount.
  bool get isCompleted => status == 'completed';

  /// Progress toward the target, 0..1.
  double get progress =>
      targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0.0, 1.0);
}

extension FinancialAnalysiX on FinancialAnalysi {
  /// Parsed depletion date, if predicted.
  DateTime? get depletionDateOrNull => predictedDepletionDate;
}
