import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';

void main() {
  late SalaryWiseDatabase db;

  setUp(() {
    db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Income records', () {
    test('inserts and reads income', () async {
      await db.insertIncome(IncomeCompanion.insert(
        title: 'Salary',
        amount: 2500000,
        category: 'salary',
        date: DateTime(2026, 12, 1),
        incomeType: 'salary',
      ));
      final all = await db.getAllIncome();
      expect(all, hasLength(1));
      expect(all.first.amount, 2500000);
    });

    test('prevents duplicate salary for the same month', () async {
      await db.insertIncome(IncomeCompanion.insert(
        title: 'Salary',
        amount: 2500000,
        category: 'salary',
        date: DateTime(2026, 12, 1),
        incomeType: 'salary',
      ));
      expect(await db.hasSalaryForPeriod(2026, 12), isTrue);
      expect(await db.hasSalaryForPeriod(2027, 1), isFalse);
    });

    test('filters income by date range', () async {
      await db.insertIncome(IncomeCompanion.insert(
        title: 'Dec salary',
        amount: 100,
        category: 'salary',
        date: DateTime(2026, 12, 1),
        incomeType: 'salary',
      ));
      await db.insertIncome(IncomeCompanion.insert(
        title: 'Nov salary',
        amount: 200,
        category: 'salary',
        date: DateTime(2026, 11, 1),
        incomeType: 'salary',
      ));
      final december = await db.getIncomeByDateRange(
          DateTime(2026, 12, 1), DateTime(2026, 12, 31, 23, 59));
      expect(december, hasLength(1));
      expect(december.first.title, 'Dec salary');
    });
  });

  group('Expense records', () {
    test('inserts expenses linked to a category', () async {
      final categoryId = await db.insertExpenseCategory(
          ExpenseCategoriesCompanion.insert(name: 'Food'));
      await db.insertExpense(ExpensesCompanion.insert(
        title: 'Groceries',
        amount: 45000,
        categoryId: categoryId,
        date: DateTime(2026, 12, 5),
        paymentMethod: 'cash',
      ));
      final expenses = await db.getAllExpenses();
      expect(expenses, hasLength(1));
      expect(expenses.first.categoryId, categoryId);
    });
  });

  group('Savings and goals', () {
    test('goal progress can be updated', () async {
      final goalId = await db.insertSavingsGoal(SavingsGoalsCompanion.insert(
        title: 'Emergency fund',
        targetAmount: 1000000,
      ));
      final goal = await db.getSavingsGoal(goalId);
      expect(goal, isNotNull);
      await db.updateSavingsGoal(SavingsGoalsCompanion(
        id: Value(goalId),
        currentAmount: const Value(250000),
      ));
      final updated = await db.getSavingsGoal(goalId);
      expect(updated!.currentAmount, 250000);
    });
  });

  group('Pending sync queue', () {
    test('enqueues and counts operations', () async {
      await db.enqueueOperation(PendingOperationsCompanion.insert(
        clientId: 'client-1',
        entityType: 'EXPENSE',
        action: 'CREATE',
        payload: '{"title":"Lunch"}',
      ));
      expect(await db.countPendingOperations(), 1);
      final pending = await db.getPendingOperations();
      expect(pending.first.clientId, 'client-1');
    });

    test('marks operations applied and clears them', () async {
      final id = await db.enqueueOperation(PendingOperationsCompanion.insert(
        clientId: 'client-2',
        entityType: 'INCOME',
        action: 'CREATE',
        payload: '{}',
      ));
      await db.updateOperationStatus(id, 'applied', serverId: 42);
      expect(await db.countPendingOperations(), 0);
      await db.deleteAppliedOperations();
      expect(await db.select(db.pendingOperations).get(), isEmpty);
    });

    test('client ids are unique (idempotency)', () async {
      await db.enqueueOperation(PendingOperationsCompanion.insert(
        clientId: 'duplicate-id',
        entityType: 'EXPENSE',
        action: 'CREATE',
        payload: '{}',
      ));
      expect(
        () => db.enqueueOperation(PendingOperationsCompanion.insert(
          clientId: 'duplicate-id',
          entityType: 'EXPENSE',
          action: 'CREATE',
          payload: '{}',
        )),
        throwsA(anything),
      );
    });
  });

  group('Notification deduplication', () {
    test('detects a recent duplicate', () async {
      await db.insertAppNotification(AppNotificationsCompanion.insert(
        title: 'Spending at 70%',
        message: 'You have used 70% of your budget.',
        notificationType: 'SPENDING_THRESHOLD',
      ));
      expect(
        await db.hasRecentDuplicateNotification(
            'Spending at 70%', 'You have used 70% of your budget.', 60),
        isTrue,
      );
      expect(
        await db.hasRecentDuplicateNotification(
            'Spending at 70%', 'Different message', 60),
        isFalse,
      );
    });

    test('marking read keeps the notification content', () async {
      final id = await db.insertAppNotification(AppNotificationsCompanion.insert(
        title: 'Important',
        message: 'Keep me',
        notificationType: 'GENERAL',
      ));
      await db.markNotificationRead(id);
      final rows = await db.getAllNotifications();
      expect(rows.first.isRead, isTrue);
      expect(rows.first.title, 'Important');
      expect(rows.first.message, 'Keep me');
    });
  });

  group('Settings', () {
    test('upserts a single settings row', () async {
      await db.upsertSettings(const SettingsCompanion(currency: Value('USD')));
      await db.upsertSettings(
          const SettingsCompanion(monthlySavingsTarget: Value(50000)));
      final all = await db.getAllSettings();
      expect(all, hasLength(1));
      expect(all.first.monthlySavingsTarget, 50000);
    });
  });

  group('Financial analysis', () {
    test('stores analyses and finds the latest', () async {
      await db.insertFinancialAnalysis(FinancialAnalysisCompanion.insert(
        analysisDate: Value(DateTime(2026, 12, 10, 8)),
        periodStart: DateTime(2026, 12, 1),
        periodEnd: DateTime(2026, 12, 10),
        totalIncome: 100,
        totalExpenses: 50,
        availableBalance: 50,
        averageDailySpending: 5,
        predictedExpenses: 20,
        predictedEndBalance: 30,
        financialRiskLevel: 'low',
      ));
      await db.insertFinancialAnalysis(FinancialAnalysisCompanion.insert(
        analysisDate: Value(DateTime(2026, 12, 20, 8)),
        periodStart: DateTime(2026, 12, 11),
        periodEnd: DateTime(2026, 12, 20),
        totalIncome: 200,
        totalExpenses: 150,
        availableBalance: 50,
        averageDailySpending: 15,
        predictedExpenses: 60,
        predictedEndBalance: -10,
        financialRiskLevel: 'high',
      ));
      final latest = await db.getLatestFinancialAnalysis();
      expect(latest, isNotNull);
      expect(latest!.financialRiskLevel, 'high');
    });
  });
}
