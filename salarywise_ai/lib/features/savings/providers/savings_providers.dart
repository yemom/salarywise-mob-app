
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../data/savings_repository.dart';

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
