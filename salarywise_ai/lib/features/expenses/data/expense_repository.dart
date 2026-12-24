
import 'package:drift/drift.dart';

import '../../../core/database/salarywise_database.dart';
import '../../../core/sync/sync_service.dart';

/// Local-first repository for expenses and categories.
class ExpenseRepository {
  ExpenseRepository(this._db, this._sync);

  final SalaryWiseDatabase _db;
  final SyncService _sync;

  Stream<List<Expense>> watchAll() => _db.watchAllExpenses();

  Stream<List<ExpenseCategory>> watchCategories() => _db.watchAllExpenseCategories();

  Future<List<Expense>> getByDateRange(DateTime start, DateTime end) =>
      _db.getExpensesByDateRange(start, end);

  /// Find an existing category by name or create it locally.
  Future<int> ensureCategory(String name) async {
    final categories = await _db.getAllExpenseCategories();
    for (final category in categories) {
      if (category.name.toLowerCase() == name.toLowerCase()) return category.id;
    }
    return _db.insertExpenseCategory(
      ExpenseCategoriesCompanion.insert(name: name),
    );
  }

  Future<int> addExpense({
    required String title,
    required int amountMinor,
    required String categoryName,
    required DateTime date,
    String paymentMethod = 'cash',
    String? description,
    bool recurring = false,
  }) async {
    final categoryId = await ensureCategory(categoryName);
    final id = await _db.insertExpense(ExpensesCompanion.insert(
      title: title,
      amount: amountMinor,
      categoryId: categoryId,
      date: date,
      paymentMethod: paymentMethod,
      description: Value(description),
      isRecurring: Value(recurring),
    ));
    await _sync.enqueue(
      entityType: 'EXPENSE',
      action: 'CREATE',
      localId: id,
      payload: {
        'title': title,
        'amount': _major(amountMinor),
        'transactionDate': date.toUtc().toIso8601String(),
        'paymentMethod': paymentMethod,
        'description': description,
        'recurring': recurring,
        'expenseType': recurring ? 'fixed' : 'variable',
      },
    );
    return id;
  }

  Future<void> updateExpense({
    required int id,
    required String title,
    required int amountMinor,
    required String categoryName,
    required DateTime date,
    String paymentMethod = 'cash',
    String? description,
    bool recurring = false,
  }) async {
    final categoryId = await ensureCategory(categoryName);
    await (_db.update(_db.expenses)..where((t) => t.id.equals(id))).write(
      ExpensesCompanion(
        title: Value(title),
        amount: Value(amountMinor),
        categoryId: Value(categoryId),
        date: Value(date),
        paymentMethod: Value(paymentMethod),
        description: Value(description),
        isRecurring: Value(recurring),
      ),
    );
    await _sync.enqueue(
      entityType: 'EXPENSE',
      action: 'UPDATE',
      localId: id,
      payload: {
        'serverId': id,
        'title': title,
        'amount': _major(amountMinor),
        'transactionDate': date.toUtc().toIso8601String(),
        'paymentMethod': paymentMethod,
        'description': description,
        'recurring': recurring,
        'expenseType': recurring ? 'fixed' : 'variable',
      },
    );
  }

  Future<void> deleteExpense(int id) async {
    await _db.deleteExpense(id);
    await _sync.enqueue(
      entityType: 'EXPENSE',
      action: 'DELETE',
      localId: id,
      payload: {'serverId': id},
    );
  }

  String _major(int minor) => (minor / 100).toStringAsFixed(2);
}
