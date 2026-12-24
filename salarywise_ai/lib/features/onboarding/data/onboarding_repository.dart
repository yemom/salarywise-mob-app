import 'package:drift/drift.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/services/category_seeder.dart';
import 'package:salarywise_ai/core/services/secure_storage_service.dart';

/// A financial goal entered during onboarding.
class OnboardingGoal {
  final String title;
  final int targetAmountMinor;

  const OnboardingGoal({required this.title, required this.targetAmountMinor});
}

/// Complete onboarding configuration entered by the user.
class OnboardingConfig {
  final String fullName;
  final String currency;
  final int monthlySalaryMinor;
  final String salaryFrequency;
  final int salaryPaymentDay;
  final int additionalMonthlyIncomeMinor;
  final int existingSavingsMinor;
  final List<({String title, int amountMinor})> fixedExpenses;
  final List<OnboardingGoal> goals;
  final int monthlySavingsTargetMinor;
  final bool notificationsEnabled;

  const OnboardingConfig({
    required this.fullName,
    required this.currency,
    required this.monthlySalaryMinor,
    required this.salaryFrequency,
    required this.salaryPaymentDay,
    required this.additionalMonthlyIncomeMinor,
    required this.existingSavingsMinor,
    required this.fixedExpenses,
    required this.goals,
    required this.monthlySavingsTargetMinor,
    required this.notificationsEnabled,
  });
}

/// Persists onboarding configuration to the database.
class OnboardingRepository {
  final SalaryWiseDatabase _db;

  OnboardingRepository(this._db);

  /// Save the configuration. Uses a transaction so partial writes never occur.
  Future<void> save(OnboardingConfig config) async {
    await _db.transaction(() async {
      // 1. User profile.
      await _db.insertUser(UsersCompanion(
        name: Value(config.fullName),
        currency: Value(config.currency),
        salaryAmount: Value(config.monthlySalaryMinor),
        salaryFrequency: Value(config.salaryFrequency),
        salaryPaymentDate: Value(config.salaryPaymentDay),
      ));

      // 2. Default categories.
      await CategorySeeder.seedIfEmpty(_db);

      // 3. Settings.
      await _db.upsertSettings(SettingsCompanion(
        currency: Value(config.currency),
        notificationEnabled: Value(config.notificationsEnabled),
      ));

      // 4. Additional monthly income (as an expected income record).
      if (config.additionalMonthlyIncomeMinor > 0) {
        await _db.insertIncome(IncomeCompanion(
          title: const Value('Additional monthly income'),
          amount: Value(config.additionalMonthlyIncomeMinor),
          category: const Value('Other'),
          date: Value(DateTime.now()),
          incomeType: const Value('other'),
          status: const Value('expected'),
        ));
      }

      // 5. Existing savings.
      if (config.existingSavingsMinor > 0) {
        await _db.insertSaving(SavingsCompanion(
          amount: Value(config.existingSavingsMinor),
          date: Value(DateTime.now()),
          savingsType: const Value('manual'),
          description: const Value('Existing savings at setup'),
        ));
      }

      // 6. Fixed monthly expenses (recurring).
      final categories = await _db.getAllExpenseCategories();
      final otherCategory = categories.firstWhere(
        (c) => c.name == 'Other',
        orElse: () => categories.first,
      );
      for (final expense in config.fixedExpenses) {
        final matching = categories.where((c) =>
            c.name.toLowerCase() == expense.title.toLowerCase());
        final categoryId =
            matching.isNotEmpty ? matching.first.id : otherCategory.id;
        await _db.insertExpense(ExpensesCompanion(
          title: Value(expense.title),
          amount: Value(expense.amountMinor),
          categoryId: Value(categoryId),
          date: Value(DateTime.now()),
          paymentMethod: const Value('cash'),
          isRecurring: const Value(true),
          description: const Value('Fixed monthly expense from setup'),
        ));
      }

      // 7. Savings goals.
      for (final goal in config.goals) {
        await _db.insertSavingsGoal(SavingsGoalsCompanion(
          title: Value(goal.title),
          targetAmount: Value(goal.targetAmountMinor),
        ));
      }
    });

    // 8. Mark onboarding complete in secure storage.
    await SecureStorageService().setOnboardingComplete(true);
  }

  /// Update the user's core salary configuration later (from Settings).
  Future<void> updateSalaryConfig({
    required int userId,
    required int salaryMinor,
    required String currency,
    required String frequency,
    required int paymentDay,
  }) async {
    await _db.updateUser(UsersCompanion(
      id: Value(userId),
      salaryAmount: Value(salaryMinor),
      currency: Value(currency),
      salaryFrequency: Value(frequency),
      salaryPaymentDate: Value(paymentDay),
    ));
    await _db.upsertSettings(SettingsCompanion(currency: Value(currency)));
  }
}
