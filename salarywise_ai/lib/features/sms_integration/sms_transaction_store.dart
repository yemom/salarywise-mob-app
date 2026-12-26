import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/salarywise_database.dart';
import 'sms_transaction.dart';

/// DB-backed store for pending SMS-imported transactions.
/// Migrates legacy JSON pending file into Drift on first use.
class SmsTransactionStore {
  SmsTransactionStore._internal();
  static final SmsTransactionStore instance = SmsTransactionStore._internal();

  static const _fileName = 'sms_pending_transactions.json';
  bool _migrated = false;

  Future<File> get _legacyFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<void> _ensureMigrated(SalaryWiseDatabase db) async {
    if (_migrated) return;
    _migrated = true;
    try {
      final file = await _legacyFile;
      if (!await file.exists()) return;
      final contents = await file.readAsString();
      if (contents.trim().isEmpty) {
        await file.delete();
        return;
      }
      final decoded = jsonDecode(contents) as List<dynamic>;
      for (final e in decoded) {
        final tx = SmsTransaction.fromJson(e as Map<String, dynamic>);
        await db.insertSmsPending(_toCompanion(tx));
      }
      await file.delete();
    } catch (_) {
      // Leave legacy file for retry; do not crash app.
      _migrated = false;
    }
  }

  SmsPendingTransactionsCompanion _toCompanion(SmsTransaction t) {
    return SmsPendingTransactionsCompanion.insert(
      id: t.id,
      providerId: t.provider,
      sender: t.senderId ?? '',
      transactionReference: Value(t.transactionReference),
      direction: t.direction,
      transactionType: t.type,
      amountMinor: t.amountMinor,
      serviceFeeMinor: Value(t.feeMinor),
      vatMinor: Value(t.vatAmountMinor),
      additionalFeesMinor: Value(t.additionalFeesMinor),
      totalDeductedMinor: Value(t.totalDeductedMinor),
      balanceMinor: Value(t.availableBalanceMinor),
      currency: Value(t.currency),
      counterparty: Value(t.counterpartyName ?? t.merchant ?? t.payer),
      accountIdentifier: Value(t.maskedAccount ?? t.destinationAccount ?? t.sourceAccount),
      transactionDate: t.transactionDate,
      receivedAt: Value(t.receivedAt),
      description: Value(t.description),
      confidence: Value(t.confidence),
      status: const Value('pending'),
      dedupKey: t.dedupKey,
      rawMessage: const Value(null), // minimize raw SMS retention
      validationWarnings: const Value('[]'),
      nativeQueueKey: Value(t.nativeQueueKey),
      processingStatus: Value(t.processingStatus),
      classification: Value(t.classification),
      reviewReason: Value(t.reviewReason),
      needsManualReview: Value(t.needsManualReview),
      linkedTransactionId: Value(t.linkedTransactionId),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    );
  }

  SmsTransaction _fromRow(SmsPendingTransaction r) {
    final direction = r.direction;
    final type = r.transactionType;
    return SmsTransaction(
      id: r.id,
      provider: r.providerId,
      senderId: r.sender.isEmpty ? null : r.sender,
      transactionReference: r.transactionReference,
      amountMinor: r.amountMinor,
      currency: r.currency,
      direction: direction,
      type: type,
      transactionDate: r.transactionDate,
      counterpartyName: r.counterparty,
      maskedAccount: r.accountIdentifier,
      description: r.description,
      feeMinor: r.serviceFeeMinor,
      vatAmountMinor: r.vatMinor,
      additionalFeesMinor: r.additionalFeesMinor,
      totalDeductedMinor: r.totalDeductedMinor,
      availableBalanceMinor: r.balanceMinor,
      rawMessage: r.rawMessage,
      confidence: r.confidence,
      classification: r.classification,
      processingStatus: r.processingStatus,
      reviewReason: r.reviewReason,
      needsManualReview: r.needsManualReview,
      nativeQueueKey: r.nativeQueueKey,
      linkedTransactionId: r.linkedTransactionId,
      createdAt: r.createdAt,
      receivedAt: r.receivedAt,
    );
  }

  Future<List<SmsTransaction>> loadAll({SalaryWiseDatabase? db}) async {
    if (db == null) return const [];
    await _ensureMigrated(db);
    final rows = await db.getPendingSmsTransactions();
    return rows.map(_fromRow).toList();
  }

  Future<bool> addIfUnique(SmsTransaction transaction, {SalaryWiseDatabase? db}) async {
    if (db == null) return false;
    await _ensureMigrated(db);
    return db.transaction<bool>(() async {
      final existing = await db.getSmsPendingByDedupKey(transaction.dedupKey);
      if (existing != null) return false;
      if (await db.incomeDedupKeyExists(transaction.dedupKey)) return false;
      if (await db.expenseDedupKeyExists(transaction.dedupKey)) return false;
      await db.insertSmsPending(_toCompanion(transaction));
      final saved = await db.getSmsPendingByDedupKey(transaction.dedupKey);
      return saved != null;
    });
  }

  Future<void> updateClassification(
    String id,
    String classification, {
    SalaryWiseDatabase? db,
  }) async {
    if (db == null) return;
    await _ensureMigrated(db);
    await (db.update(db.smsPendingTransactions)..where((t) => t.id.equals(id)))
        .write(SmsPendingTransactionsCompanion(
      classification: Value(classification),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> remove(String id, {SalaryWiseDatabase? db}) async {
    if (db == null) return;
    await _ensureMigrated(db);
    await db.deleteSmsPendingById(id);
  }

  Future<void> reject(String id, {SalaryWiseDatabase? db}) async {
    if (db == null) return;
    await _ensureMigrated(db);
    await db.markSmsPendingRejected(id);
  }

  Future<SmsTransaction?> getById(String id, {SalaryWiseDatabase? db}) async {
    if (db == null) return null;
    await _ensureMigrated(db);
    final row = await db.getSmsPendingById(id);
    return row == null ? null : _fromRow(row);
  }

  Future<int> count({SalaryWiseDatabase? db}) async {
    if (db == null) return 0;
    await _ensureMigrated(db);
    return db.countPendingSmsTransactions();
  }

  Future<void> clear({SalaryWiseDatabase? db}) async {
    if (db != null) {
      await _ensureMigrated(db);
      await db.clearSmsPendingTransactions();
    }
    try {
      final file = await _legacyFile;
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
