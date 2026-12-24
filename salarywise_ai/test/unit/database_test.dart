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

  group('Users table', () {
    test('insert and retrieve a user', () async {
      await db.insertUser(const UsersCompanion(
        name: Value('Abebe Bikila'),
        currency: Value('ETB'),
        salaryAmount: Value(2500000),
      ));

      final users = await db.getAllUsers();
      expect(users, hasLength(1));
      expect(users.first.name, 'Abebe Bikila');
      expect(users.first.currency, 'ETB');
      expect(users.first.salaryAmount, 2500000);
    });

    test('update a user', () async {
      final id = await db.insertUser(const UsersCompanion(
        name: Value('Test User'),
        currency: Value('USD'),
      ));

      final user = await db.getUser(id);
      expect(user, isNotNull);
      await db.updateUser(UsersCompanion(
        id: Value(id),
        name: const Value('Updated User'),
      ));

      final updated = await db.getUser(id);
      expect(updated!.name, 'Updated User');
    });

    test('delete a user', () async {
      final id = await db.insertUser(const UsersCompanion(name: Value('To Delete')));
      expect(await db.hasAnyUser(), isTrue);
      await db.deleteUser(id);
      expect(await db.hasAnyUser(), isFalse);
    });
  });

  group('Income table', () {
    test('insert, retrieve and delete income', () async {
      final id = await db.insertIncome(IncomeCompanion(
        title: const Value('Monthly Salary'),
        amount: const Value(2500000),
        category: const Value('Salary'),
        date: Value(DateTime(2026, 12, 1)),
        incomeType: const Value('salary'),
        status: const Value('received'),
      ));

      final all = await db.getAllIncome();
      expect(all, hasLength(1));
      expect(all.first.title, 'Monthly Salary');
      expect(all.first.amount, 2500000);

      await db.deleteIncome(id);
      expect(await db.getAllIncome(), isEmpty);
    });

    test('date range query', () async {
      await db.insertIncome(IncomeCompanion(
        title: const Value('Nov salary'),
        amount: const Value(100000),
        category: const Value('Salary'),
        date: Value(DateTime(2026, 11, 10)),
        incomeType: const Value('salary'),
      ));
      await db.insertIncome(IncomeCompanion(
        title: const Value('Dec salary'),
        amount: const Value(200000),
        category: const Value('Salary'),
        date: Value(DateTime(2026, 12, 10)),
        incomeType: const Value('salary'),
      ));

      final december = await db.getIncomeByDateRange(
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 31),
      );
      expect(december, hasLength(1));
      expect(december.first.amount, 200000);
    });

    test('prevents duplicate salary for same period via hasSalaryForPeriod', () async {
      await db.insertIncome(IncomeCompanion(
        title: const Value('Dec salary'),
        amount: const Value(2500000),
        category: const Value('Salary'),
        date: Value(DateTime(2026, 12, 1)),
        incomeType: const Value('salary'),
      ));

      expect(await db.hasSalaryForPeriod(2026, 12), isTrue);
      expect(await db.hasSalaryForPeriod(2027, 1), isFalse);
    });
  });

  group('Expenses table', () {
    test('insert expense with category relationship', () async {
      final categoryId = await db.insertExpenseCategory(
        const ExpenseCategoriesCompanion(
          name: Value('Food and groceries'),
          isDefault: Value(true),
        ),
      );

      await db.insertExpense(ExpensesCompanion(
        title: const Value('Groceries'),
        amount: const Value(40000),
        categoryId: Value(categoryId),
        date: Value(DateTime(2026, 12, 5)),
        paymentMethod: const Value('cash'),
      ));

      final all = await db.getAllExpenses();
      expect(all, hasLength(1));
      expect(all.first.categoryId, categoryId);

      final byCategory = await db.getExpensesByCategory(categoryId);
      expect(byCategory, hasLength(1));
    });

    test('prevents duplicate recurring expense in same period', () async {
      final categoryId = await db.insertExpenseCategory(
        const ExpenseCategoriesCompanion(name: Value('Rent')),
      );
      await db.insertExpense(ExpensesCompanion(
        title: const Value('House rent'),
        amount: const Value(500000),
        categoryId: Value(categoryId),
        date: Value(DateTime(2026, 12, 1)),
        paymentMethod: const Value('bankTransfer'),
        isRecurring: const Value(true),
      ));

      expect(
        await db.hasRecurringExpenseInPeriod(
          'House rent',
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 31),
        ),
        isTrue,
      );
      expect(
        await db.hasRecurringExpenseInPeriod(
          'House rent',
          DateTime(2027, 1, 1),
          DateTime(2027, 1, 31),
        ),
        isFalse,
      );
    });
  });

  group('Savings and goals', () {
    test('insert savings linked to a goal', () async {
      final goalId = await db.insertSavingsGoal(const SavingsGoalsCompanion(
        title: Value('Emergency fund'),
        targetAmount: Value(1000000),
      ));
      await db.insertSaving(SavingsCompanion(
        amount: const Value(100000),
        date: Value(DateTime(2026, 12, 10)),
        goalId: Value(goalId),
      ));

      final goals = await db.getAllSavingsGoals();
      final savings = await db.getAllSavings();
      expect(goals, hasLength(1));
      expect(savings, hasLength(1));
      expect(savings.first.goalId, goalId);
    });
  });

  group('Notifications', () {
    test('duplicate prevention within time window', () async {
      await db.insertAppNotification(const AppNotificationsCompanion(
        title: Value('Spending Warning'),
        message: Value('You have used 70% of your monthly budget.'),
        notificationType: Value('spendingWarning'),
      ));

      expect(
        await db.hasRecentDuplicateNotification(
            'Spending Warning', 'You have used 70% of your monthly budget.', 60),
        isTrue,
      );
      expect(
        await db.hasRecentDuplicateNotification(
            'Spending Warning', 'Different message', 60),
        isFalse,
      );
    });

    test('mark notification as read', () async {
      final id = await db.insertAppNotification(const AppNotificationsCompanion(
        title: Value('Alert'),
        message: Value('Message'),
        notificationType: Value('general'),
      ));
      expect(await db.getUnreadNotifications(), hasLength(1));
      await db.markNotificationRead(id);
      expect(await db.getUnreadNotifications(), isEmpty);
    });
  });

  group('Settings', () {
    test('upsert settings', () async {
      await db.upsertSettings(const SettingsCompanion(currency: Value('ETB')));
      var settings = await db.getAllSettings();
      expect(settings, hasLength(1));
      expect(settings.first.currency, 'ETB');

      await db.upsertSettings(const SettingsCompanion(currency: Value('USD')));
      settings = await db.getAllSettings();
      expect(settings, hasLength(1));
      expect(settings.first.currency, 'USD');
    });
  });

  group('Financial analysis', () {
    test('prevent duplicate analysis for same period', () async {
      final start = DateTime(2026, 12, 1);
      final end = DateTime(2026, 12, 10);
      await db.insertFinancialAnalysis(FinancialAnalysisCompanion(
        periodStart: Value(start),
        periodEnd: Value(end),
        totalIncome: const Value(2500000),
        totalExpenses: const Value(1000000),
        availableBalance: const Value(1500000),
        averageDailySpending: const Value(100000),
        predictedExpenses: const Value(1200000),
        predictedEndBalance: const Value(300000),
        financialRiskLevel: const Value('good'),
      ));

      expect(await db.hasAnalysisForPeriod(start, end), isTrue);
      expect(
        await db.hasAnalysisForPeriod(DateTime(2026, 12, 11), DateTime(2026, 12, 20)),
        isFalse,
      );
    });
  });
}
