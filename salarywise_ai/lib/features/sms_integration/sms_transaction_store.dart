import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'sms_transaction.dart';

/// File-based JSON store for pending SMS-imported transactions.
///
/// Pending review transactions are persisted here so they survive app
/// restarts. Once a transaction is confirmed/rejected it is removed from this
/// store and written to the Drift `expenses`/`income` tables.
class SmsTransactionStore {
  SmsTransactionStore._internal();
  static final SmsTransactionStore instance = SmsTransactionStore._internal();

  static const _fileName = 'sms_pending_transactions.json';

  Directory? _appDir;
  File? _file;

  Future<File> get _dbFile async {
    if (_file != null) return _file!;
    _appDir ??= await getApplicationDocumentsDirectory();
    _file = File('${_appDir!.path}/$_fileName');
    return _file!;
  }

  /// Load all pending transactions from disk.
  Future<List<SmsTransaction>> loadAll() async {
    try {
      final file = await _dbFile;
      if (!await file.exists()) return const [];
      final contents = await file.readAsString();
      final decoded = jsonDecode(contents) as List<dynamic>;
      return decoded
          .map((e) => SmsTransaction.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return const [];
    }
  }

  /// Save all pending transactions to disk (full rewrite).
  Future<void> saveAll(List<SmsTransaction> transactions) async {
    final file = await _dbFile;
    final json = transactions.map((t) => t.toJson()).toList();
    await file.writeAsString(jsonEncode(json));
  }

  /// Add a transaction if it is not already present (dedup by dedupKey).
  /// Returns true if the transaction was added, false if it was a duplicate.
  Future<bool> addIfUnique(SmsTransaction transaction) async {
    final existing = await loadAll();
    if (existing.any((t) => t.dedupKey == transaction.dedupKey)) {
      return false;
    }
    existing.add(transaction);
    await saveAll(existing);
    return true;
  }

  /// Remove a transaction by id.
  Future<void> remove(String id) async {
    final existing = await loadAll();
    existing.removeWhere((t) => t.id == id);
    await saveAll(existing);
  }

  /// Get a transaction by id.
  Future<SmsTransaction?> getById(String id) async {
    final all = await loadAll();
    try {
      return all.firstWhere((t) => t.id == id);
    } on StateError {
      return null;
    }
  }

  /// Count pending transactions.
  Future<int> count() async => (await loadAll()).length;

  /// Clear all pending transactions.
  Future<void> clear() async {
    final file = await _dbFile;
    if (await file.exists()) await file.delete();
  }
}
