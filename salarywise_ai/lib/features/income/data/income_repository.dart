
import 'package:drift/drift.dart';

import '../../../core/database/salarywise_database.dart';
import '../../../core/sync/sync_service.dart';

/// Local-first repository for income records.
///
/// Every write is persisted to SQLite immediately and enqueued for backend
/// synchronization with a client-generated UUID (idempotent server-side).
class IncomeRepository {
  IncomeRepository(this._db, this._sync);

  final SalaryWiseDatabase _db;
  final SyncService _sync;

  Stream<List<IncomeData>> watchAll() => _db.watchAllIncome();

  Future<List<IncomeData>> getByDateRange(DateTime start, DateTime end) =>
      _db.getIncomeByDateRange(start, end);

  /// Whether a salary entry already exists for the given month.
  Future<bool> hasSalaryForPeriod(DateTime date) =>
      _db.hasSalaryForPeriod(date.year, date.month);

  Future<int> addIncome({
    required String title,
    required int amountMinor,
    required String category,
    required DateTime date,
    required String incomeType,
    String status = 'received',
    String? description,
  }) async {
    final id = await _db.insertIncome(IncomeCompanion.insert(
      title: title,
      amount: amountMinor,
      category: category,
      date: date,
      incomeType: incomeType,
      status: Value(status),
      description: Value(description),
    ));
    await _sync.enqueue(
      entityType: 'INCOME',
      action: 'CREATE',
      localId: id,
      payload: {
        'title': title,
        'amount': _major(amountMinor),
        'category': category,
        'transactionDate': date.toUtc().toIso8601String(),
        'incomeType': incomeType,
        'status': status,
        'description': description,
      },
    );
    return id;
  }

  Future<void> updateIncome({
    required int id,
    required String title,
    required int amountMinor,
    required String category,
    required DateTime date,
    required String incomeType,
    String status = 'received',
    String? description,
  }) async {
    await (_db.update(_db.income)..where((t) => t.id.equals(id))).write(
      IncomeCompanion(
        title: Value(title),
        amount: Value(amountMinor),
        category: Value(category),
        date: Value(date),
        incomeType: Value(incomeType),
        status: Value(status),
        description: Value(description),
      ),
    );
    await _sync.enqueue(
      entityType: 'INCOME',
      action: 'UPDATE',
      localId: id,
      payload: {
        'serverId': id,
        'title': title,
        'amount': _major(amountMinor),
        'category': category,
        'transactionDate': date.toUtc().toIso8601String(),
        'incomeType': incomeType,
        'status': status,
        'description': description,
      },
    );
  }

  Future<void> deleteIncome(int id) async {
    await _db.deleteIncome(id);
    await _sync.enqueue(
      entityType: 'INCOME',
      action: 'DELETE',
      localId: id,
      payload: {'serverId': id},
    );
  }

  String _major(int minor) => (minor / 100).toStringAsFixed(2);
}
