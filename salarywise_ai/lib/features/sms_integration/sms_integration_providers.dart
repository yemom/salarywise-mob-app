import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/features/sms_integration/sms_integration_service.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction_store.dart';

/// Stream-like provider for pending SMS transactions (re-fetched on demand).
final pendingSmsTransactionsProvider =
    FutureProvider<List<SmsTransaction>>((ref) async {
  final store = SmsTransactionStore.instance;
  return store.loadAll();
});

/// Count of pending SMS transactions awaiting review.
final pendingSmsCountProvider = FutureProvider<int>((ref) async {
  final store = SmsTransactionStore.instance;
  return store.count();
});

/// Force-refresh pending SMS transactions provider.
final refreshPendingSmsProvider =
    StateProvider.autoDispose<int>((ref) => 0);

final pendingSmsTransactionsFilteredProvider =
    FutureProvider<List<SmsTransaction>>((ref) async {
      // The refresh counter triggers re-fetch when incremented.
      final _ = ref.watch(refreshPendingSmsProvider);
      final store = SmsTransactionStore.instance;
      return store.loadAll();
    });

/// Whether any SMS transactions are pending review.
final hasPendingSmsProvider = FutureProvider<bool>((ref) async {
  final store = SmsTransactionStore.instance;
  return (await store.count()) > 0;
});
