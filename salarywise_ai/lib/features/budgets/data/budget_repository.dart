
import 'package:drift/drift.dart';

import '../../../core/database/salarywise_database.dart';
import '../../../core/sync/sync_service.dart';

/// Local-first repository for budgets.
class BudgetRepository {
  BudgetRepository(this._db, this._sync);

  final SalaryWiseDatabase _db;
  final SyncService _sync;

  Stream<List<Budget>> watchAll() => _db.watchAllBudgets();

  Future<int> addBudget({
    required String categoryName,
    required int allocatedMinor,
    required DateTime periodStart,
    required DateTime periodEnd,
    int? categoryId,
  }) async {
    final id = await _db.insertBudget(BudgetsCompanion.insert(
      categoryName: Value(categoryName),
      allocatedAmount: allocatedMinor,
      periodStart: periodStart,
      periodEnd: periodEnd,
      categoryId: Value(categoryId),
    ));
    await _sync.enqueue(
      entityType: 'BUDGET',
      action: 'CREATE',
      localId: id,
      payload: {
        'categoryName': categoryName,
        'allocatedAmount': (allocatedMinor / 100).toStringAsFixed(2),
        'periodStart': _date(periodStart),
        'periodEnd': _date(periodEnd),
        'categoryId': categoryId,
      },
    );
    return id;
  }

  Future<void> deleteBudget(int id) async {
    await _db.deleteBudget(id);
    await _sync.enqueue(entityType: 'BUDGET', action: 'DELETE', localId: id,
        payload: {'serverId': id});
  }

  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
