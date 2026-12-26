import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/core/services/sms_native_service.dart';
import 'package:salarywise_ai/features/sms_integration/parser_registry.dart';
import 'package:salarywise_ai/features/sms_integration/sms_parser.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction_store.dart';
import 'package:uuid/uuid.dart';

/// Status of the SMS integration feature.
enum SmsIntegrationStatus {
  disabled,      // User has not enabled SMS integration
  enabled,       // SMS integration is active
  permissionDenied, // RECEIVE_SMS permission not granted
  unavailable,   // Native SMS not supported on this platform
}

/// Result of attempting to import an SMS transaction.
class SmsImportResult {
  const SmsImportResult({
    this.transaction,
    this.status = SmsParseStatus.pendingReview,
    this.rejectionReason,
    this.isDuplicate = false,
  });

  final ParsedSmsTransaction? transaction;
  final SmsParseStatus status;
  final String? rejectionReason;
  final bool isDuplicate;
}

/// Main service for SMS-based financial transaction detection.
///
/// Coordinates between the native SMS receiver, the parser registry, and the
/// local pending-transaction store. All parsing happens on-device; no SMS
/// content is uploaded to any server.
class SmsIntegrationService {
  SmsIntegrationService(this._ref, this._registry);

  final Ref _ref;
  final SmsParserRegistry _registry;
  final Uuid _uuid = const Uuid();
  final SmsTransactionStore _store = SmsTransactionStore.instance;

  StreamSubscription<Map<String, dynamic>?>? _smsSubscription;

  /// Initialize the service: listen for incoming SMS from the native layer.
  Future<void> init() async {
    await _startListening();
  }

  /// Dispose resources.
  Future<void> dispose() async {
    await _smsSubscription?.cancel();
    _smsSubscription = null;
  }

  /// Start listening to the native SMS event stream.
  Future<void> _startListening() async {
    final enabled = await SmsNativeService.instance.isSmsEnabled();
    if (!enabled) return;

    _smsSubscription?.cancel();
    _smsSubscription = SmsNativeService.instance.smsStream.listen(
      (raw) async {
        if (raw == null) return;
        final sender = raw['sender'] as String?;
        final body = raw['body'] as String?;
        final timestamp = (raw['timestamp'] as num?)?.toInt() ?? 0;
        if (sender == null || body == null) return;
        await _processIncomingSms(sender, body, timestamp);
      },
      onError: (e) {
        // Stream errors are non-fatal; keep listening.
      },
    );
  }

  /// Process a single incoming SMS message end-to-end.
  Future<SmsImportResult> _processIncomingSms(
      String sender, String body, int timestamp) async {
    // Skip OTP/verification messages.
    if (_looksLikeOtp(body)) {
      return const SmsImportResult(
        status: SmsParseStatus.rejected,
        rejectionReason: 'OTP or verification message - not a financial transaction',
      );
    }

    // Find a parser that supports this sender/message.
    final parser = _registry.find(sender, body);
    if (parser == null) {
      return const SmsImportResult(
        status: SmsParseStatus.rejected,
        rejectionReason: 'No supported provider for this sender',
      );
    }

    // Parse the message.
    final parsed = parser.parse(sender, body);
    if (parsed == null) {
      return const SmsImportResult(
        status: SmsParseStatus.rejected,
        rejectionReason: 'Parser could not extract transaction data',
      );
    }

    // Validate the parsed transaction.
    if (!parser.validate(parsed)) {
      return SmsImportResult(
        transaction: parsed,
        status: SmsParseStatus.pendingReview,
        rejectionReason: 'Parsed transaction failed validation - needs review',
      );
    }

    // Convert to pending record.
    final pending = SmsTransaction.fromParsed(parsed, _uuid.v4());

    // Deduplication: skip if we already have this exact transaction.
    final isDuplicate = await _store.addIfUnique(pending);
    if (isDuplicate) {
      return const SmsImportResult(
        status: SmsParseStatus.rejected,
        rejectionReason: 'Duplicate transaction already recorded',
        isDuplicate: true,
      );
    }

    // Determine status based on confidence.
    final status = parsed.confidence >= parser.minConfidence
        ? SmsParseStatus.confirmed
        : SmsParseStatus.pendingReview;

    // Notify Riverpod listeners that new data is available.
    _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();

    return SmsImportResult(
      transaction: parsed,
      status: status,
    );
  }

  /// Check whether a message looks like an OTP or verification code.
  bool _looksLikeOtp(String message) {
    final lower = message.toLowerCase();
    final otpIndicators = [
      'otp', 'verification code', 'verify', 'login code', 'confirmation code',
      'password reset', 'activation code', 'secure code',
    ];
    if (otpIndicators.any((i) => lower.contains(i))) return true;
    // Short message with only a 4-6 digit code is likely an OTP.
    final digitsOnly = lower.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length >= 4 && digitsOnly.length <= 6 && lower.length < 40) {
      return true;
    }
    return false;
  }

  // ------------------------------------------------------------------
  // Public API
  // ------------------------------------------------------------------

  /// Load all pending (unreviewed) SMS transactions.
  Future<List<SmsTransaction>> getPending() => _store.loadAll();

  /// Get the count of pending transactions.
  Future<int> getPendingCount() => _store.count();

  /// Enable SMS integration (persists consent and starts listening).
  Future<void> enable() async {
    await SmsNativeService.instance.setSmsEnabled(true);
    await _startListening();
  }

  /// Disable SMS integration (stops processing and clears pending data per user choice).
  Future<void> disable({bool deletePendingData = false}) async {
    await SmsNativeService.instance.setSmsEnabled(false);
    await _smsSubscription?.cancel();
    _smsSubscription = null;
    if (deletePendingData) {
      await _store.clear();
    }
  }

  /// Get supported providers and their enabled state.
  Future<List<Map<String, dynamic>>> getSupportedProviders() async {
    final providers = await SmsNativeService.instance.getSupportedProviders();
    // Override enabled state from the local registry.
    return providers.map((p) {
      final id = p['id'] as String?;
      if (id != null) {
        p['enabled'] = _registry.isEnabled(id);
      }
      return p;
    }).toList();
  }

  /// Enable or disable a specific provider.
  Future<void> setProviderEnabled(String providerId, bool enabled) async {
    _registry.setEnabled(providerId, enabled);
  }

  /// Confirm a pending SMS transaction: write it to Drift (expense or income)
  /// and remove it from the pending store.
  Future<bool> confirm(
    SmsTransaction transaction, {
    required bool isExpense,
    required String title,
    required int categoryId,
    required String paymentMethod,
    String? description,
    DateTime? transactionDate,
  }) async {
    final db = _ref.read(databaseProvider);
    final amount = transaction.amountMinor;
    final date = transactionDate ?? transaction.transactionDate;

    try {
      if (isExpense) {
        await db.insertExpense(ExpensesCompanion.insert(
          title: title,
          amount: amount,
          categoryId: categoryId,
          date: date,
          paymentMethod: paymentMethod,
          description: Value(
            '${_provenanceDescription(transaction)}\n${description ?? ''}',
          ),
          isRecurring: Value(false),
        ));
      } else {
        await db.insertIncome(IncomeCompanion.insert(
          title: title,
          amount: amount,
          category: _categoryNameFor(transaction.suggestedCategory),
          date: date,
          description: Value(
            '${_provenanceDescription(transaction)}\n${description ?? ''}',
          ),
          incomeType: 'other',
          status: const Value('received'),
        ));
      }

      // Remove from pending store after successful write.
      await _store.remove(transaction.id);
      _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Reject a pending SMS transaction (remove from store without writing).
  Future<void> reject(SmsTransaction transaction) async {
    await _store.remove(transaction.id);
    _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
  }

  /// Build a provenance description that is stored with the transaction so
  /// its origin (SMS vs manual vs bank API) is always explainable.
  String _provenanceDescription(SmsTransaction transaction) {
    final buffer = StringBuffer()
      ..writeln('Source: SMS (${transaction.provider})')
      ..writeln('Sender: ${transaction.senderId ?? 'unknown'}');
    if (transaction.transactionReference != null) {
      buffer.writeln('Reference: ${transaction.transactionReference}');
    }
    buffer.writeln('Provenance: sms_imported');
    if (transaction.confidence > 0) {
      buffer.writeln('Confidence: ${(transaction.confidence * 100).toStringAsFixed(0)}%');
    }
    return buffer.toString().trimRight();
  }

  /// Map a suggested category to an income category string.
  String _categoryNameFor(String? suggested) {
    switch (suggested) {
      case 'Transfer':
        return 'Transfer';
      case 'Cash Deposit':
        return 'Deposit';
      case 'Income':
        return 'salary';
      default:
        return 'other';
    }
  }
}

/// Notifier for SMS integration state (permissions, pending count, status).
class SmsIntegrationNotifier extends StateNotifier<SmsIntegrationState> {
  SmsIntegrationNotifier() : super(const SmsIntegrationState());

  Future<void> refreshStatus() async {
    final enabled = await SmsNativeService.instance.isSmsEnabled();
    final permission = await SmsNativeService.instance.checkPermission();
    final pending = await SmsTransactionStore.instance.count();

    state = state.copyWith(
      smsEnabled: enabled,
      smsPermissionGranted: permission,
      pendingCount: pending,
      status: _computeStatus(enabled, permission),
    );
  }

  void markPendingChanged() {
    unawaited(refreshStatus());
  }

  SmsIntegrationStatus _computeStatus(bool enabled, bool permission) {
    if (!enabled) return SmsIntegrationStatus.disabled;
    if (!permission) return SmsIntegrationStatus.permissionDenied;
    return SmsIntegrationStatus.enabled;
  }
}

class SmsIntegrationState {
  final bool smsEnabled;
  final bool smsPermissionGranted;
  final int pendingCount;
  final SmsIntegrationStatus status;

  const SmsIntegrationState({
    this.smsEnabled = false,
    this.smsPermissionGranted = false,
    this.pendingCount = 0,
    this.status = SmsIntegrationStatus.disabled,
  });

  SmsIntegrationState copyWith({
    bool? smsEnabled,
    bool? smsPermissionGranted,
    int? pendingCount,
    SmsIntegrationStatus? status,
  }) {
    return SmsIntegrationState(
      smsEnabled: smsEnabled ?? this.smsEnabled,
      smsPermissionGranted: smsPermissionGranted ?? this.smsPermissionGranted,
      pendingCount: pendingCount ?? this.pendingCount,
      status: status ?? this.status,
    );
  }
}

final smsIntegrationNotifierProvider =
    StateNotifierProvider<SmsIntegrationNotifier, SmsIntegrationState>(
  (ref) => SmsIntegrationNotifier(),
);

/// The SMS integration service provider (initialized lazily).
final smsIntegrationServiceProvider = Provider<SmsIntegrationService>((ref) {
  final registry = SmsParserRegistry();
  final service = SmsIntegrationService(ref, registry);
  // Initialize listening when the service is first created.
  unawaited(service.init());
  return service;
});
