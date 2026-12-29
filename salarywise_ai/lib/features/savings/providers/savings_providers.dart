
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../data/savings_repository.dart';
import '../domain/savings_recommendation_engine.dart';

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  return SavingsRepository(
    ref.watch(databaseProvider),
    ref.watch(syncServiceProvider),
  );
});

/// All savings contributions.
final savingsListProvider = savingsStreamProvider;

/// All savings goals.
final savingsGoalsProvider = savingsGoalsStreamProvider;

/// Total saved across all contributions (minor units).
final totalSavedProvider = Provider<int>((ref) {
  final rows = ref.watch(savingsListProvider).value ?? const [];
  return rows.fold<int>(0, (sum, r) => sum + r.amount);
});

/// Savings for the current month.
final monthlySavingsProvider = Provider<int>((ref) {
  final rows = ref.watch(savingsListProvider).value ?? const [];
  final now = DateTime.now();
  return rows
      .where((r) => r.date.year == now.year && r.date.month == now.month)
      .fold<int>(0, (sum, r) => sum + r.amount);
});

/// Dismissed recommendation IDs for the current session.
final dismissedRecommendationIdsProvider =
    StateProvider<Set<String>>((ref) => <String>{});

/// Personalized saving recommendations computed offline from live SQLite records.
final savingsRecommendationsProvider =
    Provider<List<SavingsRecommendation>>((ref) {
  final incomes = ref.watch(incomeStreamProvider).value ?? const [];
  final expenses = ref.watch(expensesStreamProvider).value ?? const [];
  final savings = ref.watch(savingsListProvider).value ?? const [];
  final categories =
      ref.watch(expenseCategoriesStreamProvider).value ?? const [];
  final goals = ref.watch(savingsGoalsProvider).value ?? const [];
  final currency = ref.watch(currencyCodeProvider);
  final settings = ref.watch(currentSettingsProvider);
  final dismissed = ref.watch(dismissedRecommendationIdsProvider);

  final all = SavingsRecommendationEngine.recommend(
    income: incomes,
    expenses: expenses,
    savings: savings,
    categories: categories,
    goals: goals,
    currency: currency,
    now: DateTime.now(),
    monthlySavingsTarget: settings?.monthlySavingsTarget ?? 0,
  );
  return all.where((r) => !dismissed.contains(r.id)).toList();
});
