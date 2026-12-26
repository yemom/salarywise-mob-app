import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction_store.dart';

/// Stream-like provider for pending SMS transactions (re-fetched on demand).
final pendingSmsTransactionsProvider =
    FutureProvider<List<SmsTransaction>>((ref) async {
  final db = ref.watch(databaseProvider);
  return SmsTransactionStore.instance.loadAll(db: db);
});

/// Count of pending SMS transactions awaiting review.
final pendingSmsCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(databaseProvider);
  return SmsTransactionStore.instance.count(db: db);
});

/// Force-refresh pending SMS transactions provider.
final refreshPendingSmsProvider =
    StateProvider.autoDispose<int>((ref) => 0);

final pendingSmsTransactionsFilteredProvider =
    FutureProvider<List<SmsTransaction>>((ref) async {
      final _ = ref.watch(refreshPendingSmsProvider);
      final db = ref.watch(databaseProvider);
      return SmsTransactionStore.instance.loadAll(db: db);
    });

/// Whether any SMS transactions are pending review.
final hasPendingSmsProvider = FutureProvider<bool>((ref) async {
  final db = ref.watch(databaseProvider);
  return (await SmsTransactionStore.instance.count(db: db)) > 0;
});

/// Dead-letter / failed SMS messages requiring manual attention.
final deadLetterSmsProvider = FutureProvider<List<SmsDeadLetter>>((ref) async {
  final _ = ref.watch(refreshPendingSmsProvider);
  final db = ref.watch(databaseProvider);
  return db.getManualReviewDeadLetters();
});

/// Own-account transfers excluded from income/expenses.
final ownAccountTransfersProvider =
    StreamProvider<List<OwnAccountTransfer>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllOwnAccountTransfers();
});
