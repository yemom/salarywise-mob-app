
import 'package:drift/drift.dart';

import '../../../core/database/salarywise_database.dart';
import '../../../core/services/secure_storage_service.dart';

/// Persists the initial financial profile gathered during onboarding.
class SetupRepository {
  SetupRepository(this._db);

  final SalaryWiseDatabase _db;

  Future<void> completeSetup({
    required String fullName,
    required int salaryMinor,
    required String currency,
    required int salaryPaymentDay,
    required String salaryFrequency,
    required int monthlySavingsTargetMinor,
    int additionalIncomeMinor = 0,
    int existingSavingsMinor = 0,
    int fixedExpensesMinor = 0,
    String? financialGoalTitle,
    int? financialGoalTargetMinor,
  }) async {
    // 1. User profile
    await _db.insertUser(UsersCompanion.insert(
      name: fullName,
      currency: Value(currency),
      salaryAmount: Value(salaryMinor),
      salaryFrequency: Value(salaryFrequency),
      salaryPaymentDate: Value(salaryPaymentDay),
    ));

    // 2. Settings
    await _db.upsertSettings(SettingsCompanion(
      currency: Value(currency),
      monthlySavingsTarget: Value(monthlySavingsTargetMinor),
    ));

    // 3. Default expense categories
    if ((await _db.getAllExpenseCategories()).isEmpty) {
      for (final name in _defaultCategories) {
        await _db.insertExpenseCategory(ExpenseCategoriesCompanion.insert(
          name: name,
          isDefault: const Value(true),
        ));
      }
    }

    final now = DateTime.now();

    // 4. Optional initial records
    if (additionalIncomeMinor > 0) {
      await _db.insertIncome(IncomeCompanion.insert(
        title: 'Additional income',
        amount: additionalIncomeMinor,
        category: 'other',
        date: now,
        incomeType: 'other',
      ));
    }
    if (fixedExpensesMinor > 0) {
      final categories = await _db.getAllExpenseCategories();
      final rentId = categories.firstWhere((c) => c.name == 'Rent').id;
      await _db.insertExpense(ExpensesCompanion.insert(
        title: 'Fixed monthly expenses',
        amount: fixedExpensesMinor,
        categoryId: rentId,
        date: now,
        paymentMethod: 'bankTransfer',
        isRecurring: const Value(true),
      ));
    }
    if (existingSavingsMinor > 0) {
      await _db.insertSaving(SavingsCompanion.insert(
        amount: existingSavingsMinor,
        date: now,
        savingsType: const Value('manual'),
        description: const Value('Opening balance'),
      ));
    }
    if (financialGoalTitle != null &&
        financialGoalTitle.isNotEmpty &&
        (financialGoalTargetMinor ?? 0) > 0) {
      await _db.insertSavingsGoal(SavingsGoalsCompanion.insert(
        title: financialGoalTitle,
        targetAmount: financialGoalTargetMinor!,
      ));
    }

    await SecureStorageService().setOnboardingComplete(true);
  }

  static const List<String> _defaultCategories = [
    'Food and groceries',
    'Transportation',
    'Rent',
    'Electricity',
    'Water',
    'Internet',
    'Mobile data',
    'Education',
    'Healthcare',
    'Entertainment',
    'Clothing',
    'Family support',
    'Debt',
    'Shopping',
    'Emergency expenses',
    'Other',
  ];
}
