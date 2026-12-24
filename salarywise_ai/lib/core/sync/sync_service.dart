
import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/salarywise_database.dart';
import '../network/api_client.dart';
import '../network/api_config.dart';
import '../services/connectivity_service.dart';
import '../services/secure_storage_service.dart';

/// Status of the offline synchronization queue.
enum SyncStatus { idle, syncing, offline, error, unauthenticated }

/// Offline-first synchronization.
///
/// Financial writes are saved to SQLite immediately and enqueued as
/// [PendingOperation]s with a client-generated UUID. When connectivity returns
/// the queue is pushed to the backend (each operation is idempotent server-side)
/// and server changes are pulled back.
class SyncService {
  SyncService(this._db) {
    _connectivitySubscription =
        ConnectivityService().connectivityStream.listen((online) {
      if (online && _currentStatus != SyncStatus.syncing) {
        unawaited(syncNow());
      }
    });
  }

  final SalaryWiseDatabase _db;
  final ApiClient _api = ApiClient();
  final Uuid _uuid = const Uuid();

  StreamSubscription<bool>? _connectivitySubscription;
  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  SyncStatus _currentStatus = SyncStatus.idle;

  Stream<SyncStatus> get statusStream => _statusController.stream;
  SyncStatus get status => _currentStatus;

  /// Enqueue a locally-created/modified record for later synchronization.
  Future<String> enqueue({
    required String entityType,
    required String action,
    required Map<String, dynamic> payload,
    int? localId,
    int? serverId,
  }) async {
    final clientId = _uuid.v4();
    await _db.enqueueOperation(PendingOperationsCompanion.insert(
      clientId: clientId,
      entityType: entityType,
      action: action,
      payload: jsonEncode(payload),
      localId: Value(localId),
      serverId: Value(serverId),
    ));
    return clientId;
  }

  /// Number of operations waiting to sync.
  Future<int> pendingCount() => _db.countPendingOperations();

  /// Push queued operations and pull server changes.
  Future<SyncStatus> syncNow() async {
    if (!ConnectivityService().isConnected) {
      return _setStatus(SyncStatus.offline);
    }
    final token = await SecureStorageService().getAccessToken();
    if (token == null || token.isEmpty) {
      return _setStatus(SyncStatus.unauthenticated);
    }

    _setStatus(SyncStatus.syncing);
    try {
      await _push();
      await _pull();
      await _db.deleteAppliedOperations();
      await SecureStorageService().setLastSyncAt(DateTime.now());
      return _setStatus(SyncStatus.idle);
    } catch (e) {
      return _setStatus(SyncStatus.error);
    }
  }

  Future<void> _push() async {
    final pending = await _db.getPendingOperations();
    if (pending.isEmpty) return;

    final operations = pending.map((op) {
      Map<String, dynamic> payload;
      try {
        payload = jsonDecode(op.payload) as Map<String, dynamic>;
      } catch (_) {
        payload = <String, dynamic>{};
      }
      return {
        'clientId': op.clientId,
        'entityType': op.entityType,
        'action': op.action,
        'payload': payload,
        'clientUpdatedAt': op.updatedAt.toIso8601String(),
      };
    }).toList();

    final result = await _api.post(
      ApiConfig.syncPushPath,
      body: {'operations': operations},
    );

    final results = (result is Map ? result['results'] : null) as List? ?? const [];
    for (final entry in results) {
      if (entry is! Map) continue;
      final clientId = entry['clientId'] as String?;
      final status = entry['status'] as String?;
      if (clientId == null) continue;
      final op = pending.where((p) => p.clientId == clientId).firstOrNull;
      if (op == null) continue;
      switch (status) {
        case 'APPLIED':
        case 'DUPLICATE':
          await _db.updateOperationStatus(op.id, 'applied',
              serverId: (entry['serverId'] as num?)?.toInt());
        case 'CONFLICT':
          await _db.updateOperationStatus(op.id, 'conflict',
              errorMessage: entry['message'] as String?, retryCount: op.retryCount);
        default:
          await _db.updateOperationStatus(op.id, 'error',
              errorMessage: entry['message'] as String?,
              retryCount: op.retryCount + 1);
      }
    }
  }

  Future<void> _pull() async {
    final lastSync = await SecureStorageService().getLastSyncAt();
    final query = lastSync == null ? null : {'since': lastSync.toUtc().toIso8601String()};
    final result = await _api.get(ApiConfig.syncPullPath, query: query);
    if (result is! Map) return;

    await _mergeIncomes(result['incomes']);
    await _mergeExpenses(result['expenses']);
    await _mergeGoals(result['goals']);
    await _mergeSavings(result['savings']);
    await _mergeBudgets(result['budgets']);
  }

  Future<void> _mergeIncomes(Object? raw) async {
    if (raw is! List) return;
    for (final item in raw) {
      if (item is! Map) continue;
      final title = item['title'] as String? ?? '';
      final amount = _toMinor(item['amount']);
      final date = DateTime.tryParse(item['transactionDate'] as String? ?? '');
      if (title.isEmpty || date == null) continue;
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
      final existing = await _db.getIncomeByDateRange(date, endOfDay);
      if (existing.any((e) => e.title == title && e.amount == amount)) continue;
      await _db.insertIncome(IncomeCompanion.insert(
        title: title,
        amount: amount,
        category: item['category'] as String? ?? 'other',
        date: date,
        description: Value(item['description'] as String?),
        incomeType: item['incomeType'] as String? ?? 'other',
        status: Value(item['status'] as String? ?? 'received'),
      ));
    }
  }

  Future<void> _mergeExpenses(Object? raw) async {
    if (raw is! List) return;
    for (final item in raw) {
      if (item is! Map) continue;
      final title = item['title'] as String? ?? '';
      final amount = _toMinor(item['amount']);
      final date = DateTime.tryParse(item['transactionDate'] as String? ?? '');
      if (title.isEmpty || date == null) continue;
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
      final existing = await _db.getExpensesByDateRange(date, endOfDay);
      if (existing.any((e) => e.title == title && e.amount == amount)) continue;
      final categoryId = (item['categoryId'] as num?)?.toInt();
      if (categoryId == null) continue; // category mapping requires a server id
      await _db.insertExpense(ExpensesCompanion.insert(
        title: title,
        amount: amount,
        categoryId: categoryId,
        date: date,
        paymentMethod: item['paymentMethod'] as String? ?? 'cash',
        description: Value(item['description'] as String?),
        isRecurring: Value(item['recurring'] == true),
      ));
    }
  }

  Future<void> _mergeGoals(Object? raw) async {
    if (raw is! List) return;
    final existing = await _db.getAllSavingsGoals();
    for (final item in raw) {
      if (item is! Map) continue;
      final title = item['title'] as String? ?? '';
      final target = _toMinor(item['targetAmount']);
      if (title.isEmpty || target <= 0) continue;
      if (existing.any((g) => g.title == title && g.targetAmount == target)) {
        continue;
      }
      final current = _toMinor(item['currentAmount']);
      final targetDate =
          DateTime.tryParse(item['targetDate'] as String? ?? '');
      await _db.insertSavingsGoal(SavingsGoalsCompanion.insert(
        title: title,
        targetAmount: target,
        currentAmount: Value(current),
        targetDate: Value(targetDate),
        status: Value(item['status'] as String? ?? 'active'),
      ));
    }
  }

  Future<void> _mergeSavings(Object? raw) async {
    if (raw is! List) return;
    final existing = await _db.getAllSavings();
    for (final item in raw) {
      if (item is! Map) continue;
      final amount = _toMinor(item['amount']);
      final date =
          DateTime.tryParse(item['transactionDate'] as String? ?? '');
      if (amount <= 0 || date == null) continue;
      final desc = item['description'] as String?;
      if (existing.any((s) =>
          s.amount == amount &&
          s.date.year == date.year &&
          s.date.month == date.month &&
          s.date.day == date.day &&
          s.description == desc)) {
        continue;
      }
      await _db.insertSaving(SavingsCompanion.insert(
        amount: amount,
        date: date,
        savingsType: Value(item['savingsType'] as String? ?? 'manual'),
        goalId: Value((item['goalId'] as num?)?.toInt()),
        description: Value(desc),
      ));
    }
  }

  Future<void> _mergeBudgets(Object? raw) async {
    if (raw is! List) return;
    final existing = await _db.getAllBudgets();
    for (final item in raw) {
      if (item is! Map) continue;
      final amount = _toMinor(item['amount']);
      final start = DateTime.tryParse(item['periodStart'] as String? ?? '');
      final end = DateTime.tryParse(item['periodEnd'] as String? ?? '');
      if (amount <= 0 || start == null || end == null) continue;
      final categoryId = (item['categoryId'] as num?)?.toInt();
      if (existing.any((b) =>
          b.categoryId == categoryId &&
          b.allocatedAmount == amount &&
          b.periodStart.year == start.year &&
          b.periodStart.month == start.month &&
          b.periodStart.day == start.day)) {
        continue;
      }
      await _db.insertBudget(BudgetsCompanion.insert(
        categoryId: Value(categoryId),
        allocatedAmount: amount,
        periodStart: start,
        periodEnd: end,
      ));
    }
  }

  int _toMinor(Object? majorAmount) {
    if (majorAmount == null) return 0;
    if (majorAmount is int) return majorAmount * 100;
    if (majorAmount is num) return (majorAmount * 100).round();
    return ((double.tryParse(majorAmount.toString()) ?? 0) * 100).round();
  }

  SyncStatus _setStatus(SyncStatus status) {
    _currentStatus = status;
    if (!_statusController.isClosed) _statusController.add(status);
    return status;
  }

  Future<void> dispose() async {
    await _connectivitySubscription?.cancel();
    await _statusController.close();
  }
}
