
import 'package:drift/drift.dart';

import '../../../core/database/salarywise_database.dart';
import '../../../core/sync/sync_service.dart';

/// Local-first repository for savings and savings goals.
class SavingsRepository {
  SavingsRepository(this._db, this._sync);

  final SalaryWiseDatabase _db;
  final SyncService _sync;

  Stream<List<Saving>> watchSavings() => _db.watchAllSavings();

  Stream<List<SavingsGoal>> watchGoals() => _db.watchAllSavingsGoals();

  Future<int> addSaving({
    required int amountMinor,
    required DateTime date,
    String savingsType = 'manual',
    int? goalId,
    String? description,
  }) async {
    final id = await _db.insertSaving(SavingsCompanion.insert(
      amount: amountMinor,
      date: date,
      savingsType: Value(savingsType),
      goalId: Value(goalId),
      description: Value(description),
    ));
    if (goalId != null) {
      final goal = await _db.getSavingsGoal(goalId);
      if (goal != null) {
        final delta = savingsType == 'withdrawal' ? -amountMinor : amountMinor;
        final newAmount = (goal.currentAmount + delta).clamp(0, 1 << 62);
        await (_db.update(_db.savingsGoals)..where((t) => t.id.equals(goalId))).write(
          SavingsGoalsCompanion(
            currentAmount: Value(newAmount),
            status: Value(newAmount >= goal.targetAmount ? 'completed' : 'active'),
          ),
        );
      }
    }
    await _sync.enqueue(
      entityType: 'SAVING',
      action: 'CREATE',
      localId: id,
      payload: {
        'amount': (amountMinor / 100).toStringAsFixed(2),
        'savingsType': savingsType,
        'goalId': goalId,
        'transactionDate': date.toUtc().toIso8601String(),
        'description': description,
      },
    );
    return id;
  }

  Future<void> deleteSaving(int id) async {
    final existing = await (_db.select(_db.savings)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing != null && existing.goalId != null) {
      final goal = await _db.getSavingsGoal(existing.goalId!);
      if (goal != null) {
        final delta =
            existing.savingsType == 'withdrawal' ? existing.amount : -existing.amount;
        final newAmount = (goal.currentAmount + delta).clamp(0, 1 << 62);
        await (_db.update(_db.savingsGoals)
              ..where((t) => t.id.equals(goal.id)))
            .write(
          SavingsGoalsCompanion(
            currentAmount: Value(newAmount),
            status: Value(newAmount >= goal.targetAmount ? 'completed' : 'active'),
          ),
        );
      }
    }
    await _db.deleteSaving(id);
    await _sync.enqueue(entityType: 'SAVING', action: 'DELETE', localId: id,
        payload: {'serverId': id});
  }

  Future<int> addGoal({
    required String title,
    required int targetAmountMinor,
    DateTime? targetDate,
  }) async {
    final id = await _db.insertSavingsGoal(SavingsGoalsCompanion.insert(
      title: title,
      targetAmount: targetAmountMinor,
      targetDate: Value(targetDate),
    ));
    await _sync.enqueue(
      entityType: 'SAVINGS_GOAL',
      action: 'CREATE',
      localId: id,
      payload: {
        'title': title,
        'targetAmount': (targetAmountMinor / 100).toStringAsFixed(2),
        'targetDate': targetDate?.toIso8601String().split('T').first,
      },
    );
    return id;
  }

  Future<void> deleteGoal(int id) async {
    await _db.deleteSavingsGoal(id);
    await _sync.enqueue(entityType: 'SAVINGS_GOAL', action: 'DELETE', localId: id,
        payload: {'serverId': id});
  }
}
