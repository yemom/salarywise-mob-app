
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/sync/sync_service.dart';
import '../data/income_repository.dart';

final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  return IncomeRepository(
    ref.watch(databaseProvider),
    ref.watch(syncServiceProvider),
  );
});

/// All income records (newest first).
final incomeListProvider = incomeStreamProvider;

/// Income for the current month in minor units.
final monthlyIncomeTotalProvider = Provider<int>((ref) {
  final rows = ref.watch(incomeListProvider).value ?? const [];
  final now = DateTime.now();
  return rows
      .where((r) => r.date.year == now.year && r.date.month == now.month)
      .fold<int>(0, (sum, r) => sum + r.amount);
});

/// Current month salary received (minor units).
final monthlySalaryProvider = Provider<int>((ref) {
  final rows = ref.watch(incomeListProvider).value ?? const [];
  final now = DateTime.now();
  return rows
      .where((r) =>
          r.date.year == now.year &&
          r.date.month == now.month &&
          r.incomeType == 'salary')
      .fold<int>(0, (sum, r) => sum + r.amount);
});

/// Pending offline operations count (for the sync indicator).
final pendingSyncCountProvider = StreamProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchPendingOperations().map((ops) => ops.length);
});

/// Current sync status.
final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  return ref.watch(syncServiceProvider).statusStream;
});
