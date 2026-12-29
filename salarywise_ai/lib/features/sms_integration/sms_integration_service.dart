import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/analysis/analysis_runner_core.dart';
import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/notifications/local_notification_engine.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/core/services/notification_service.dart';
import 'package:salarywise_ai/core/services/sms_native_service.dart';
import 'package:salarywise_ai/features/sms_integration/parser_registry.dart';
import 'package:salarywise_ai/features/sms_integration/sms_parser.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction_processor.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction_store.dart';
import 'package:uuid/uuid.dart';

/// Status of the SMS integration feature.
enum SmsIntegrationStatus {
  disabled, // User has not enabled SMS integration
  enabled, // SMS integration is active
  permissionDenied, // RECEIVE_SMS permission not granted
  unavailable, // Native SMS not supported on this platform
}

/// Result of attempting to confirm a pending SMS transaction.
enum SmsConfirmResult {
  confirmed,
  alreadyConfirmed,
  rejected,
  validationFailed,
  persistenceFailed,
  notFound,
}

/// Explicit processing outcome for an incoming SMS message.
enum SmsProcessingOutcome {
  stored,
  duplicate,
  otp,
  unsupportedProvider,
  invalidMessage,
  parseFailed,
  temporarilyFailed,
  permanentlyRejected,
}

/// Gateway over native SMS queue operations (injectable for tests).
abstract class SmsNativeGateway {
  Future<bool> isSmsEnabled();
  Future<void> setSmsEnabled(bool enabled);
  Future<bool> checkPermission();
  Future<Map<String, dynamic>> getPermissionStatus();
  Future<List<Map<String, dynamic>>> drainPendingSms();
  Future<void> ackSms(String key);
  Future<List<Map<String, dynamic>>> readInbox({
    int limit = 300,
    DateTime? since,
    bool ascending = false,
  });
  Future<List<Map<String, dynamic>>> getSupportedProviders();
  Stream<Map<String, dynamic>?> get smsStream;
}

class _DefaultSmsNativeGateway implements SmsNativeGateway {
  const _DefaultSmsNativeGateway();
  @override
  Future<bool> isSmsEnabled() => SmsNativeService.instance.isSmsEnabled();
  @override
  Future<void> setSmsEnabled(bool enabled) =>
      SmsNativeService.instance.setSmsEnabled(enabled);
  @override
  Future<bool> checkPermission() => SmsNativeService.instance.checkPermission();
  @override
  Future<Map<String, dynamic>> getPermissionStatus() =>
      SmsNativeService.instance.getPermissionStatus();
  @override
  Future<List<Map<String, dynamic>>> drainPendingSms() =>
      SmsNativeService.instance.drainPendingSms();
  @override
  Future<void> ackSms(String key) => SmsNativeService.instance.ackSms(key);
  @override
  Future<List<Map<String, dynamic>>> readInbox({
    int limit = 300,
    DateTime? since,
    bool ascending = false,
  }) =>
      SmsNativeService.instance
          .readInbox(limit: limit, since: since, ascending: ascending);
  @override
  Future<List<Map<String, dynamic>>> getSupportedProviders() =>
      SmsNativeService.instance.getSupportedProviders();
  @override
  Stream<Map<String, dynamic>?> get smsStream =>
      SmsNativeService.instance.smsStream;
}

class SmsImportResult {
  const SmsImportResult({
    this.transaction,
    this.status = SmsParseStatus.pendingReview,
    this.outcome = SmsProcessingOutcome.stored,
    this.rejectionReason,
    this.isDuplicate = false,
    this.shouldAck = false,
  });

  final ParsedSmsTransaction? transaction;
  final SmsParseStatus status;
  final SmsProcessingOutcome outcome;
  final String? rejectionReason;
  final bool isDuplicate;
  final bool shouldAck;
}

/// Main service for SMS-based financial transaction detection.
///
/// Coordinates between the native SMS receiver, the parser registry, and the
/// local pending-transaction store. All parsing happens on-device; no SMS
/// content is uploaded to any server.
class SmsIntegrationService {
  SmsIntegrationService(
    this._ref,
    this._registry, {
    SmsNativeGateway? nativeGateway,
    this.maxRetries = 3,
    this.baseRetryDelay = const Duration(seconds: 2),
  }) : _native = nativeGateway ?? const _DefaultSmsNativeGateway();

  final Ref _ref;
  final SmsParserRegistry _registry;
  final SmsNativeGateway _native;
  final int maxRetries;
  final Duration baseRetryDelay;
  final Uuid _uuid = const Uuid();
  final SmsTransactionStore _store = SmsTransactionStore.instance;
  final SmsTransactionProcessor _processor = const SmsTransactionProcessor();
  SalaryWiseDatabase get _db => _ref.read(databaseProvider);

  StreamSubscription<Map<String, dynamic>?>? _smsSubscription;
  Future<void> _processingChain = Future.value();
  final Set<String> _inFlightKeys = <String>{};
  bool _draining = false;
  bool _syncInProgress = false;

  /// Initialize the service: listen for incoming SMS from the native layer.
  Future<void> init() async {
    await _startListening();
    await _drainPersistedNativeMessages();
  }

  /// Drain any natively persisted SMS messages (safe to call repeatedly).
  Future<void> drainNow() async {
    await _drainPersistedNativeMessages();
  }

  /// Dispose resources.
  Future<void> dispose() async {
    await _smsSubscription?.cancel();
    _smsSubscription = null;
  }

  Future<void> _drainPersistedNativeMessages() async {
    if (_draining) return;
    _draining = true;
    try {
      final enabled = await _native.isSmsEnabled();
      if (!enabled) return;
      final pending = await _native.drainPendingSms();
      for (final raw in pending) {
        final sender = raw['sender'] as String?;
        final body = raw['body'] as String?;
        final timestamp = (raw['timestamp'] as num?)?.toInt() ?? 0;
        final key = raw['key'] as String? ?? '';
        await _enqueueSerialized(key, () async {
          if (sender == null ||
              body == null ||
              sender.trim().isEmpty ||
              body.trim().isEmpty) {
            try {
              await _recordDeadLetterFailure(
                nativeQueueKey: key.isEmpty
                    ? 'invalid_${DateTime.now().microsecondsSinceEpoch}'
                    : key,
                sender: sender ?? '',
                providerId: null,
                error: 'Invalid or empty SMS payload',
                diagnosticBody: body ?? '',
                permanent: true,
              );
              if (key.isNotEmpty) await _native.ackSms(key);
            } catch (_) {
              // Leave unacked if DB write fails.
            }
            return;
          }
          final result = await processQueueItem(
            sender: sender,
            body: body,
            timestamp: timestamp,
            nativeQueueKey: key.isEmpty ? null : key,
          );
          if (key.isNotEmpty && result.shouldAck) {
            await _native.ackSms(key);
          }
        });
      }
    } finally {
      _draining = false;
    }
  }

  /// Start listening to the native SMS event stream.
  Future<void> _startListening() async {
    final enabled = await _native.isSmsEnabled();
    if (!enabled) return;

    await _smsSubscription?.cancel();
    _smsSubscription = _native.smsStream.listen(
      (raw) async {
        if (raw == null) return;
        final sender = raw['sender'] as String?;
        final body = raw['body'] as String?;
        final timestamp = (raw['timestamp'] as num?)?.toInt() ?? 0;
        final key = raw['key'] as String? ?? '';
        await _enqueueSerialized(key, () async {
          if (sender == null ||
              body == null ||
              sender.trim().isEmpty ||
              body.trim().isEmpty) {
            if (key.isNotEmpty) await _native.ackSms(key);
            return;
          }
          final result = await processQueueItem(
            sender: sender,
            body: body,
            timestamp: timestamp,
            nativeQueueKey: key.isEmpty ? null : key,
          );
          if (key.isNotEmpty && result.shouldAck) {
            await _native.ackSms(key);
          }
        });
      },
      onError: (e) {
        // Stream errors are non-fatal; keep listening.
      },
    );
  }

  Future<void> _enqueueSerialized(String key, Future<void> Function() task) {
    if (key.isNotEmpty && _inFlightKeys.contains(key)) {
      return _processingChain;
    }
    if (key.isNotEmpty) _inFlightKeys.add(key);
    final next = _processingChain.then((_) async {
      try {
        await task();
      } finally {
        if (key.isNotEmpty) _inFlightKeys.remove(key);
      }
    });
    _processingChain = next.catchError((_) {});
    return next;
  }

  static bool shouldAckForOutcome(SmsProcessingOutcome outcome) {
    switch (outcome) {
      case SmsProcessingOutcome.stored:
      case SmsProcessingOutcome.duplicate:
      case SmsProcessingOutcome.otp:
      case SmsProcessingOutcome.unsupportedProvider:
      case SmsProcessingOutcome.invalidMessage:
      case SmsProcessingOutcome.permanentlyRejected:
        return true;
      case SmsProcessingOutcome.parseFailed:
      case SmsProcessingOutcome.temporarilyFailed:
        return false;
    }
  }

  /// Process a single queue item with bounded retries, dead-letter transition,
  /// and explicit acknowledgement policy.
  Future<SmsImportResult> processQueueItem({
    required String sender,
    required String body,
    required int timestamp,
    String? nativeQueueKey,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();

    // Respect exponential retry backoff if this key is already in retry state.
    if (nativeQueueKey != null && nativeQueueKey.isNotEmpty) {
      try {
        final existingDl = await _db.getSmsDeadLetterByKey(nativeQueueKey);
        if (existingDl != null) {
          if (existingDl.processingStatus == 'dead_letter' ||
              existingDl.processingStatus == 'permanently_rejected' ||
              existingDl.processingStatus == 'dismissed' ||
              existingDl.processingStatus == 'resolved') {
            return SmsImportResult(
              status: SmsParseStatus.rejected,
              outcome: SmsProcessingOutcome.permanentlyRejected,
              rejectionReason: existingDl.lastError ?? 'Dead-lettered message',
              shouldAck: true,
            );
          }
          if (existingDl.nextRetryAt != null &&
              currentTime.isBefore(existingDl.nextRetryAt!)) {
            return const SmsImportResult(
              status: SmsParseStatus.rejected,
              outcome: SmsProcessingOutcome.parseFailed,
              rejectionReason: 'Waiting for retry backoff',
              shouldAck: false,
            );
          }
        }
      } catch (_) {
        return const SmsImportResult(
          status: SmsParseStatus.rejected,
          outcome: SmsProcessingOutcome.temporarilyFailed,
          rejectionReason: 'Database unavailable while checking retry state',
          shouldAck: false,
        );
      }
    }

    final result = await _processIncomingSms(
      sender,
      body,
      timestamp,
      nativeQueueKey: nativeQueueKey,
    );

    if (result.outcome == SmsProcessingOutcome.parseFailed &&
        nativeQueueKey != null &&
        nativeQueueKey.isNotEmpty) {
      try {
        final transitionedToDeadLetter = await _recordDeadLetterFailure(
          nativeQueueKey: nativeQueueKey,
          sender: sender,
          providerId: _registry.find(sender, body)?.providerId,
          error: result.rejectionReason ?? 'Parse failed',
          diagnosticBody: body,
          permanent: false,
          now: currentTime,
        );
        if (transitionedToDeadLetter) {
          _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
          return SmsImportResult(
            status: SmsParseStatus.rejected,
            outcome: SmsProcessingOutcome.permanentlyRejected,
            rejectionReason:
                'Moved to manual review after $maxRetries failed attempts',
            shouldAck: true,
          );
        }
        return SmsImportResult(
          status: SmsParseStatus.rejected,
          outcome: SmsProcessingOutcome.parseFailed,
          rejectionReason: result.rejectionReason,
          shouldAck: false,
        );
      } catch (_) {
        return const SmsImportResult(
          status: SmsParseStatus.rejected,
          outcome: SmsProcessingOutcome.temporarilyFailed,
          rejectionReason: 'Database unavailable while recording retry state',
          shouldAck: false,
        );
      }
    }

    if (result.outcome == SmsProcessingOutcome.invalidMessage &&
        nativeQueueKey != null &&
        nativeQueueKey.isNotEmpty) {
      try {
        await _recordDeadLetterFailure(
          nativeQueueKey: nativeQueueKey,
          sender: sender,
          providerId: null,
          error: result.rejectionReason ?? 'Invalid message',
          diagnosticBody: body,
          permanent: true,
          now: currentTime,
        );
        _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
      } catch (_) {
        return const SmsImportResult(
          status: SmsParseStatus.rejected,
          outcome: SmsProcessingOutcome.temporarilyFailed,
          rejectionReason: 'Database unavailable while recording invalid message',
          shouldAck: false,
        );
      }
    }

    if (result.outcome == SmsProcessingOutcome.stored &&
        nativeQueueKey != null &&
        nativeQueueKey.isNotEmpty) {
      try {
        final dl = await _db.getSmsDeadLetterByKey(nativeQueueKey);
        if (dl != null) await _db.markDeadLetterResolved(dl.id);
      } catch (_) {}
    }

    return result;
  }

  Future<bool> _recordDeadLetterFailure({
    required String nativeQueueKey,
    required String sender,
    required String? providerId,
    required String error,
    required String diagnosticBody,
    required bool permanent,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final existing = await _db.getSmsDeadLetterByKey(nativeQueueKey);
    final nextRetryCount = (existing?.retryCount ?? 0) + 1;
    final isDeadLetter = permanent || nextRetryCount >= maxRetries;
    final status = permanent
        ? 'permanently_rejected'
        : (isDeadLetter ? 'dead_letter' : 'retrying');
    final delayFactor = 1 << ((nextRetryCount - 1).clamp(0, 5) * 2);
    final nextRetryAt = isDeadLetter
        ? null
        : currentTime.add(Duration(
            milliseconds: baseRetryDelay.inMilliseconds * delayFactor));

    await _db.upsertSmsDeadLetter(
      SmsDeadLettersCompanion.insert(
        id: existing?.id ?? _uuid.v4(),
        nativeQueueKey: nativeQueueKey,
        providerId: Value(providerId),
        sender: sender,
        processingStatus: Value(status),
        retryCount: Value(nextRetryCount),
        firstReceivedAt: existing?.firstReceivedAt ?? currentTime,
        lastAttemptedAt: currentTime,
        nextRetryAt: Value(nextRetryAt),
        lastError: Value(error),
        diagnosticInfo: Value(maskSensitiveDiagnostic(diagnosticBody)),
        needsManualReview: Value(isDeadLetter),
        createdAt: Value(existing?.createdAt ?? currentTime),
        updatedAt: Value(currentTime),
      ),
    );
    return isDeadLetter;
  }

  /// Masks digits/account numbers and truncates to avoid storing full raw SMS.
  static String maskSensitiveDiagnostic(String body) {
    final cleaned = body.replaceAll(RegExp(r'\s+'), ' ').trim();
    final masked = cleaned.replaceAllMapped(
      RegExp(r'\b\d{6,}\b'),
      (m) {
        final s = m.group(0)!;
        return '***${s.substring(s.length - 3)}';
      },
    );
    if (masked.length <= 120) return masked;
    return '${masked.substring(0, 117)}...';
  }

  /// Process a single incoming SMS message end-to-end.
  Future<SmsImportResult> _processIncomingSms(
      String sender, String body, int timestamp,
      {String? nativeQueueKey}) async {
    if (sender.trim().isEmpty || body.trim().isEmpty) {
      return const SmsImportResult(
        status: SmsParseStatus.rejected,
        outcome: SmsProcessingOutcome.invalidMessage,
        rejectionReason: 'Empty sender or message body',
        shouldAck: true,
      );
    }

    // Skip OTP/verification messages.
    if (_looksLikeOtp(body)) {
      return const SmsImportResult(
        status: SmsParseStatus.rejected,
        outcome: SmsProcessingOutcome.otp,
        rejectionReason:
            'OTP or verification message - not a financial transaction',
        shouldAck: true,
      );
    }

    // Find a parser that supports this sender/message.
    final parser = _registry.find(sender, body);
    if (parser == null) {
      return const SmsImportResult(
        status: SmsParseStatus.rejected,
        outcome: SmsProcessingOutcome.unsupportedProvider,
        rejectionReason: 'No supported provider for this sender',
        shouldAck: true,
      );
    }

    // Parse the message.
    final receivedAt = timestamp > 0
        ? DateTime.fromMillisecondsSinceEpoch(timestamp)
        : null;
    final parsed = parser.parse(sender, body, receivedAt: receivedAt);
    if (parsed == null) {
      return const SmsImportResult(
        status: SmsParseStatus.rejected,
        outcome: SmsProcessingOutcome.parseFailed,
        rejectionReason: 'Parser could not extract transaction data',
        shouldAck: false,
      );
    }

    // Validate, classify, deduplicate, and atomically persist/auto-confirm via SmsTransactionProcessor.
    final valid = parser.validate(parsed);
    final pending = SmsTransaction.fromParsed(
      parsed,
      _uuid.v4(),
      nativeQueueKey: nativeQueueKey,
      reviewReason:
          valid ? null : 'Parsed transaction failed validation - needs review',
      needsManualReview: !valid,
    );

    final report = await _processor.process(
      db: _db,
      parsed: parsed,
      parser: parser,
      pending: pending,
      rawBody: body,
    );

    switch (report.result) {
      case SmsAutoProcessResult.duplicate:
      case SmsAutoProcessResult.alreadyProcessed:
        return SmsImportResult(
          status: SmsParseStatus.rejected,
          outcome: SmsProcessingOutcome.duplicate,
          rejectionReason:
              report.attentionReason ?? 'Duplicate transaction already recorded',
          isDuplicate: true,
          shouldAck: true,
        );
      case SmsAutoProcessResult.invalidTransaction:
        return SmsImportResult(
          status: SmsParseStatus.rejected,
          outcome: SmsProcessingOutcome.invalidMessage,
          rejectionReason: report.attentionReason ?? 'Invalid transaction',
          shouldAck: true,
        );
      case SmsAutoProcessResult.persistenceFailed:
        return const SmsImportResult(
          status: SmsParseStatus.rejected,
          outcome: SmsProcessingOutcome.temporarilyFailed,
          rejectionReason: 'Database persistence failed - will retry',
          shouldAck: false,
        );
      case SmsAutoProcessResult.autoConfirmedExpense:
      case SmsAutoProcessResult.autoConfirmedIncome:
      case SmsAutoProcessResult.autoConfirmedTransfer:
        _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
        return SmsImportResult(
          transaction: parsed,
          status: SmsParseStatus.confirmed,
          outcome: SmsProcessingOutcome.stored,
          shouldAck: true,
        );
      case SmsAutoProcessResult.needsAttention:
        _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
        return SmsImportResult(
          transaction: parsed,
          status: SmsParseStatus.pendingReview,
          outcome: SmsProcessingOutcome.stored,
          rejectionReason: report.attentionReason,
          shouldAck: true,
        );
    }
  }

  /// Check whether a message looks like an OTP or verification code.
  bool _looksLikeOtp(String message) {
    final lower = message.toLowerCase();
    final otpIndicators = [
      'otp',
      'verification code',
      'verify',
      'login code',
      'confirmation code',
      'password reset',
      'activation code',
      'secure code',
    ];
    if (otpIndicators.any((i) => lower.contains(i))) return true;
    // Short message with only a 4-6 digit code is likely an OTP.
    final digitsOnly = lower.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length >= 4 && digitsOnly.length <= 6 && lower.length < 40) {
      return true;
    }
    return false;
  }

  /// Drain and process SMS messages persisted natively while Flutter was unavailable.
  Future<void> drainAndProcessPendingNativeSms() => drainNow();

  /// Dead-letter & manual attention management.
  Future<List<SmsDeadLetter>> getDeadLetters() =>
      _db.getManualReviewDeadLetters();

  Future<void> dismissDeadLetter(String id) async {
    await _db.markDeadLetterDismissed(id);
    _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
  }

  Future<void> retryDeadLetter(String id) async {
    final dl = await _db.getSmsDeadLetterById(id);
    if (dl == null) return;
    await _db.upsertSmsDeadLetter(
      SmsDeadLettersCompanion(
        id: Value(dl.id),
        nativeQueueKey: Value(dl.nativeQueueKey),
        providerId: Value(dl.providerId),
        sender: Value(dl.sender),
        processingStatus: const Value('retrying'),
        retryCount: const Value(0),
        firstReceivedAt: Value(dl.firstReceivedAt),
        lastAttemptedAt: Value(DateTime.now()),
        nextRetryAt: const Value(null),
        lastError: Value(dl.lastError),
        diagnosticInfo: Value(dl.diagnosticInfo),
        needsManualReview: const Value(false),
        createdAt: Value(dl.createdAt),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await drainNow();
    _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
  }

  /// Manually import/paste an SMS message (fallback when READ_SMS is unavailable).
  Future<SmsImportResult> processManualSms({
    required String sender,
    required String body,
    DateTime? receivedAt,
  }) async {
    final ts = (receivedAt ?? DateTime.now()).millisecondsSinceEpoch;
    return _processIncomingSms(sender, body, ts);
  }

  /// Import existing inbox SMS messages (requires READ_SMS permission).
  /// Delegates to batched, checkpointed [syncInbox].
  Future<Map<String, int>> importExistingInbox({
    int limit = 300,
    DateTime? since,
    bool forceFull = false,
  }) async {
    return syncInbox(
      maxMessages: limit,
      explicitSince: since,
      forceFull: forceFull || since != null,
    );
  }

  /// Batched, checkpointed incremental SMS inbox synchronization.
  ///
  /// - Reads only messages newer than the saved checkpoint (with a small
  ///   [overlap] window to catch delayed messages) or within [lookbackDays] on
  ///   the initial sync.
  /// - Sorts chronologically and processes in small batches without blocking UI.
  /// - Persists the checkpoint after each batch for safe crash recovery.
  Future<Map<String, int>> syncInbox({
    int? lookbackDays,
    int maxMessages = 500,
    int batchSize = 25,
    Duration overlap = const Duration(minutes: 10),
    DateTime? explicitSince,
    bool forceFull = false,
    DateTime? now,
    bool triggerAnalysis = true,
  }) async {
    if (_syncInProgress) {
      return const {
        'scanned': 0,
        'detected': 0,
        'imported': 0,
        'parsed': 0,
        'skipped': 0,
        'review': 0,
        'duplicates': 0,
      };
    }
    _syncInProgress = true;
    final currentTime = now ?? DateTime.now();
    final notifier = _ref.read(smsIntegrationNotifierProvider.notifier);

    try {
      notifier.setSyncProgress(const SmsSyncProgress(
        phase: SmsSyncPhase.checkingPermission,
        message: 'Checking SMS permission...',
      ));

      final perm = await _native.getPermissionStatus();
      final canRead = perm['readGranted'] == true || perm['canReadInbox'] == true;
      if (!canRead) {
        notifier.setSyncProgress(const SmsSyncProgress(
          phase: SmsSyncPhase.error,
          message: 'READ_SMS permission not granted',
        ));
        return const {
          'scanned': 0,
          'detected': 0,
          'imported': 0,
          'parsed': 0,
          'skipped': 0,
          'review': 0,
          'duplicates': 0,
        };
      }

      final settings = await _db.ensureSettings();
      final DateTime since;
      if (explicitSince != null) {
        since = explicitSince;
      } else if (!forceFull && settings.smsSyncCheckpointMs > 0) {
        since = DateTime.fromMillisecondsSinceEpoch(settings.smsSyncCheckpointMs)
            .subtract(overlap);
      } else {
        final days = lookbackDays ?? settings.smsLookbackDays;
        since = currentTime.subtract(Duration(days: days));
      }

      notifier.setSyncProgress(const SmsSyncProgress(
        phase: SmsSyncPhase.readingMessages,
        message: 'Reading transaction messages...',
      ));

      final rawMessages = await _native.readInbox(
        limit: maxMessages,
        since: since,
        ascending: true,
      );

      final messages = List<Map<String, dynamic>>.from(rawMessages)
        ..sort((a, b) {
          final tsA = (a['timestamp'] as num?)?.toInt() ?? 0;
          final tsB = (b['timestamp'] as num?)?.toInt() ?? 0;
          return tsA.compareTo(tsB);
        });

      final total = messages.length;
      var scanned = 0;
      var imported = 0;
      var parsed = 0;
      var duplicates = 0;
      var skipped = 0;
      var review = 0;
      var checkpointMs = settings.smsSyncCheckpointMs;

      for (var i = 0; i < total; i += batchSize) {
        final end = math.min(i + batchSize, total);
        final batch = messages.sublist(i, end);

        notifier.setSyncProgress(SmsSyncProgress(
          phase: SmsSyncPhase.identifyingTransactions,
          totalMessages: total,
          processedMessages: scanned,
          importedCount: imported,
          skippedCount: skipped,
          reviewCount: review,
          duplicateCount: duplicates,
          message: 'Identifying financial transactions ($scanned/$total)...',
        ));

        var batchMaxTs = checkpointMs;
        for (final raw in batch) {
          scanned++;
          final sender = raw['sender'] as String?;
          final body = raw['body'] as String?;
          final timestamp = (raw['timestamp'] as num?)?.toInt() ?? 0;
          if (timestamp > batchMaxTs) batchMaxTs = timestamp;
          if (sender == null || body == null) {
            skipped++;
            continue;
          }

          final result = await _processIncomingSms(sender, body, timestamp);
          if (result.isDuplicate) {
            duplicates++;
            skipped++;
            continue;
          }
          if (result.outcome != SmsProcessingOutcome.stored) {
            skipped++;
            continue;
          }
          imported++;
          if (result.transaction != null) parsed++;
          if (result.status == SmsParseStatus.pendingReview) {
            review++;
          }
        }

        // Persist checkpoint only after the entire batch succeeds.
        checkpointMs = math.max(checkpointMs, batchMaxTs);
        await _db.updateSmsSyncCheckpoint(
          checkpointMs: checkpointMs,
          syncTime: currentTime,
          importedCount: imported,
          skippedCount: skipped,
          reviewCount: review,
        );

        notifier.setSyncProgress(SmsSyncProgress(
          phase: SmsSyncPhase.savingTransactions,
          totalMessages: total,
          processedMessages: scanned,
          importedCount: imported,
          skippedCount: skipped,
          reviewCount: review,
          duplicateCount: duplicates,
          message: 'Saving transactions ($scanned/$total)...',
        ));

        // Yield to keep the Flutter UI responsive.
        await Future<void>.delayed(Duration.zero);
      }

      if (total == 0) {
        await _db.updateSmsSyncCheckpoint(
          checkpointMs: checkpointMs > 0
              ? checkpointMs
              : currentTime.millisecondsSinceEpoch,
          syncTime: currentTime,
          importedCount: 0,
          skippedCount: 0,
          reviewCount: 0,
        );
      }

      if (triggerAnalysis && imported > 0) {
        notifier.setSyncProgress(SmsSyncProgress(
          phase: SmsSyncPhase.updatingAnalysis,
          totalMessages: total,
          processedMessages: scanned,
          importedCount: imported,
          skippedCount: skipped,
          reviewCount: review,
          duplicateCount: duplicates,
          message: 'Updating financial analysis...',
        ));

        try {
          await AnalysisRunnerCore.runIfDue(
            db: _db,
            engine: const LocalFinancialEngine(),
            notificationEngine:
                LocalNotificationEngine(_db, NotificationService()),
            force: true,
            warningThreshold: settings.warningThreshold,
            criticalThreshold: settings.criticalThreshold,
            notificationsEnabled: settings.notificationEnabled,
            now: currentTime,
          );
        } catch (_) {}

        if (settings.notificationEnabled) {
          try {
            final notifBody = imported == 1
                ? 'Your latest transaction has been imported for review.'
                : '$imported new transactions have been imported for review.';
            final rowId = await _db.insertAppNotification(
              AppNotificationsCompanion.insert(
                title: 'SMS transactions imported',
                message: notifBody,
                notificationType: 'SMS_IMPORT_${currentTime.millisecondsSinceEpoch}',
              ),
            );
            await NotificationService().show(
              id: rowId,
              title: 'SMS transactions imported',
              body: notifBody,
              channelId: AppConstants.channelGeneral,
            );
          } catch (_) {}
        }
      }

      notifier.setSyncProgress(SmsSyncProgress(
        phase: SmsSyncPhase.completed,
        totalMessages: total,
        processedMessages: scanned,
        importedCount: imported,
        skippedCount: skipped,
        reviewCount: review,
        duplicateCount: duplicates,
        lastSyncAt: currentTime,
        message: total == 0
            ? 'Inbox up to date'
            : 'Imported $imported, skipped $skipped, review $review',
      ));
      await notifier.refreshStatus();

      return {
        'scanned': scanned,
        'detected': imported,
        'imported': imported,
        'parsed': parsed,
        'skipped': skipped,
        'review': review,
        'duplicates': duplicates,
      };
    } catch (e) {
      notifier.setSyncProgress(SmsSyncProgress(
        phase: SmsSyncPhase.error,
        message: 'Sync failed: $e',
      ));
      return const {
        'scanned': 0,
        'detected': 0,
        'imported': 0,
        'parsed': 0,
        'skipped': 0,
        'review': 0,
        'duplicates': 0,
      };
    } finally {
      _syncInProgress = false;
    }
  }

  /// Called on app startup and resume: checks permission state, drains any
  /// natively queued SMS, and runs incremental inbox sync when READ_SMS is granted.
  Future<void> runStartupSyncIfPermitted({DateTime? now}) async {
    final notifier = _ref.read(smsIntegrationNotifierProvider.notifier);
    await notifier.refreshStatus();
    final state = _ref.read(smsIntegrationNotifierProvider);

    if (state.smsPermissionGranted && state.smsEnabled) {
      await _startListening();
      await drainNow();
    }

    if (state.readSmsGranted && state.smsEnabled) {
      final currentTime = now ?? DateTime.now();
      final lastSync = state.lastSyncAt;
      final recentlySynced = lastSync != null &&
          currentTime.difference(lastSync) < const Duration(minutes: 2);
      if (!recentlySynced && !_syncInProgress) {
        await syncInbox(now: currentTime);
      }
    }
  }

  // ------------------------------------------------------------------
  // Public API
  // ------------------------------------------------------------------

  /// Load all pending (unreviewed) SMS transactions.
  Future<List<SmsTransaction>> getPending() => _store.loadAll(db: _db);

  /// Get the count of pending transactions.
  Future<int> getPendingCount() => _store.count(db: _db);

  /// Enable SMS integration (persists consent and starts listening).
  Future<void> enable() async {
    await _native.setSmsEnabled(true);
    await _startListening();
    await drainNow();
  }

  /// Disable SMS integration (stops processing and clears pending data per user choice).
  Future<void> disable({bool deletePendingData = false}) async {
    await _native.setSmsEnabled(false);
    await _smsSubscription?.cancel();
    _smsSubscription = null;
    if (deletePendingData) {
      await _store.clear(db: _db);
    }
  }

  /// Get supported providers and their enabled state.
  Future<List<Map<String, dynamic>>> getSupportedProviders() async {
    final providers = await _native.getSupportedProviders();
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

  /// Confirm a pending SMS transaction atomically and idempotently.
  /// Returns true only when confirmed or already confirmed.
  Future<bool> confirm(
    SmsTransaction transaction, {
    required bool isExpense,
    required String title,
    required int categoryId,
    required String paymentMethod,
    String? description,
    DateTime? transactionDate,
  }) async {
    final result = await confirmWithResult(
      transaction,
      isExpense: isExpense,
      title: title,
      categoryId: categoryId,
      paymentMethod: paymentMethod,
      description: description,
      transactionDate: transactionDate,
    );
    return result == SmsConfirmResult.confirmed ||
        result == SmsConfirmResult.alreadyConfirmed;
  }

  Future<SmsConfirmResult> confirmAsTransferNoImpact(
      SmsTransaction transaction) async {
    return confirmAsOwnTransfer(
      transaction,
      sourceAccount:
          transaction.sourceAccount ?? transaction.maskedAccount ?? transaction.provider,
      destinationAccount: transaction.destinationAccount ?? 'Own account',
    );
  }

  Future<SmsConfirmResult> confirmAsOwnTransfer(
    SmsTransaction transaction, {
    required String sourceAccount,
    required String destinationAccount,
    int? feeMinor,
    int? feeCategoryId,
  }) async {
    try {
      final dbResult = await _db.confirmSmsPendingAsOwnTransferAtomically(
        smsId: transaction.id,
        sourceAccount: sourceAccount,
        destinationAccount: destinationAccount,
        amountMinor: transaction.amountMinor,
        feeMinor: feeMinor ?? transaction.totalFeesMinor ?? 0,
        transferDate: transaction.transactionDate,
        reference: transaction.transactionReference,
        feeCategoryId: feeCategoryId,
        paymentMethod:
            transaction.provider == 'telebirr' ? 'mobileMoney' : 'bankTransfer',
      );
      switch (dbResult.status) {
        case 'confirmed':
          _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
          return SmsConfirmResult.confirmed;
        case 'alreadyConfirmed':
          return SmsConfirmResult.alreadyConfirmed;
        case 'rejected':
          return SmsConfirmResult.rejected;
        default:
          return SmsConfirmResult.notFound;
      }
    } catch (_) {
      return SmsConfirmResult.persistenceFailed;
    }
  }

  Future<SmsConfirmResult> confirmAsAdjustment(
    SmsTransaction transaction, {
    required String adjustmentType, // 'refund' | 'reversal'
    required String originalLedgerType, // 'expense' | 'income'
    required int originalLedgerId,
  }) async {
    try {
      final dbResult = await _db.confirmSmsPendingAsAdjustmentAtomically(
        smsId: transaction.id,
        adjustmentType: adjustmentType,
        originalLedgerType: originalLedgerType,
        originalLedgerId: originalLedgerId,
        adjustedAmountMinor: transaction.amountMinor,
        adjustmentDate: transaction.transactionDate,
        reference: transaction.transactionReference,
      );
      switch (dbResult.status) {
        case 'confirmed':
          _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
          return SmsConfirmResult.confirmed;
        case 'alreadyConfirmed':
          return SmsConfirmResult.alreadyConfirmed;
        case 'rejected':
          return SmsConfirmResult.rejected;
        case 'validationFailed':
          return SmsConfirmResult.validationFailed;
        default:
          return SmsConfirmResult.notFound;
      }
    } catch (_) {
      return SmsConfirmResult.persistenceFailed;
    }
  }

  Future<void> updateClassification(
      SmsTransaction transaction, SmsClassification classification) async {
    await _store.updateClassification(
      transaction.id,
      classification.dbValue,
      db: _db,
    );
    _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
  }

  Future<SmsConfirmResult> confirmWithResult(
    SmsTransaction transaction, {
    required bool isExpense,
    required String title,
    required int categoryId,
    required String paymentMethod,
    String? description,
    DateTime? transactionDate,
  }) async {
    final amount = transaction.amountMinor;
    if (amount <= 0) return SmsConfirmResult.validationFailed;
    final date = transactionDate ?? transaction.transactionDate;
    try {
      final db = _ref.read(databaseProvider);
      final dbResult = await db.confirmSmsPendingAtomically(
        smsId: transaction.id,
        isExpense: isExpense,
        incomeCompanion: isExpense
            ? null
            : IncomeCompanion.insert(
                title: title,
                amount: amount,
                category: _categoryNameFor(transaction),
                date: date,
                description: Value(
                    '${_provenanceDescription(transaction)}\n${description ?? ''}'
                        .trim()),
                incomeType: _incomeTypeFor(transaction),
                status: const Value('received'),
              ),
        expenseCompanion: isExpense
            ? ExpensesCompanion.insert(
                title: title,
                amount: amount,
                categoryId: categoryId,
                date: date,
                paymentMethod: paymentMethod,
                description: Value(
                    '${_provenanceDescription(transaction)}\n${description ?? ''}'
                        .trim()),
                isRecurring: const Value(false),
              )
            : null,
      );
      switch (dbResult.status) {
        case 'confirmed':
          _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
          return SmsConfirmResult.confirmed;
        case 'alreadyConfirmed':
          _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
          return SmsConfirmResult.alreadyConfirmed;
        case 'rejected':
          return SmsConfirmResult.rejected;
        case 'notFound':
        default:
          return SmsConfirmResult.notFound;
      }
    } catch (_) {
      return SmsConfirmResult.persistenceFailed;
    }
  }

  /// Reject a pending SMS transaction (mark rejected; no ledger write).
  Future<void> reject(SmsTransaction transaction) async {
    final db = _ref.read(databaseProvider);
    await _store.reject(transaction.id, db: db);
    _ref.read(smsIntegrationNotifierProvider.notifier).markPendingChanged();
  }

  String _incomeTypeFor(SmsTransaction transaction) {
    if (transaction.classification == SmsClassification.salary.dbValue) {
      return 'salary';
    }
    if (transaction.classification == SmsClassification.otherIncome.dbValue) {
      return 'other';
    }
    // Never auto-classify incoming transfer as salary.
    if (transaction.type == 'income') return 'salary';
    return 'other';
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
      buffer.writeln(
          'Confidence: ${(transaction.confidence * 100).toStringAsFixed(0)}%');
    }
    return buffer.toString().trimRight();
  }

  /// Map a transaction/suggested category to an income category string.
  String _categoryNameFor(SmsTransaction transaction) {
    if (transaction.classification == SmsClassification.salary.dbValue) {
      return 'salary';
    }
    if (transaction.classification == SmsClassification.otherIncome.dbValue) {
      return 'other';
    }
    switch (transaction.suggestedCategory) {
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

enum SmsSyncPhase {
  idle,
  checkingPermission,
  readingMessages,
  identifyingTransactions,
  checkingDuplicates,
  savingTransactions,
  updatingAnalysis,
  completed,
  error,
}

class SmsSyncProgress {
  final SmsSyncPhase phase;
  final int totalMessages;
  final int processedMessages;
  final int importedCount;
  final int skippedCount;
  final int reviewCount;
  final int duplicateCount;
  final String? message;
  final DateTime? lastSyncAt;

  const SmsSyncProgress({
    this.phase = SmsSyncPhase.idle,
    this.totalMessages = 0,
    this.processedMessages = 0,
    this.importedCount = 0,
    this.skippedCount = 0,
    this.reviewCount = 0,
    this.duplicateCount = 0,
    this.message,
    this.lastSyncAt,
  });

  bool get isRunning =>
      phase != SmsSyncPhase.idle &&
      phase != SmsSyncPhase.completed &&
      phase != SmsSyncPhase.error;

  double? get fraction =>
      totalMessages > 0 ? (processedMessages / totalMessages).clamp(0.0, 1.0) : null;
}

/// Notifier for SMS integration state (permissions, pending count, status).
class SmsIntegrationNotifier extends StateNotifier<SmsIntegrationState> {
  SmsIntegrationNotifier(this._ref, {SmsNativeGateway? nativeGateway})
      : _native = nativeGateway ?? const _DefaultSmsNativeGateway(),
        super(const SmsIntegrationState());

  final Ref _ref;
  final SmsNativeGateway _native;

  Future<void> refreshStatus() async {
    if (!mounted) return;
    final enabled = await _native.isSmsEnabled();
    final perm = await _native.getPermissionStatus();
    if (!mounted) return;
    final receiveGranted =
        perm['receiveGranted'] == true || perm['granted'] == true;
    final readGranted =
        perm['readGranted'] == true || perm['canReadInbox'] == true;
    final notificationGranted = perm['notificationGranted'] == true;
    final receiveStatus = perm['receiveStatus']?.toString() ??
        perm['status']?.toString() ??
        (receiveGranted ? 'granted' : 'notRequested');
    final readStatus = perm['readStatus']?.toString() ??
        (readGranted ? 'granted' : 'notRequested');

    final db = _ref.read(databaseProvider);
    final pending = await SmsTransactionStore.instance.count(db: db);
    final deadLetters = await db.getManualReviewDeadLetters();
    final settings = await db.ensureSettings();
    if (!mounted) return;

    state = state.copyWith(
      smsEnabled: enabled,
      smsPermissionGranted: receiveGranted,
      readSmsGranted: readGranted,
      notificationPermissionGranted: notificationGranted,
      receiveStatus: receiveStatus,
      readStatus: readStatus,
      pendingCount: pending,
      deadLetterCount: deadLetters.length,
      status: _computeStatus(enabled, receiveGranted),
      lastSyncAt: settings.lastSmsSyncAt,
      lastImportedCount: settings.lastSmsImportedCount,
      lastSkippedCount: settings.lastSmsSkippedCount,
      lastReviewCount: settings.lastSmsReviewCount,
      permissionPromptDismissed: settings.smsPermissionPromptDismissed,
    );
  }

  void setSyncProgress(SmsSyncProgress progress) {
    if (!mounted) return;
    state = state.copyWith(syncProgress: progress);
  }

  Future<void> dismissPermissionPrompt() async {
    if (!mounted) return;
    final db = _ref.read(databaseProvider);
    final row = await db.ensureSettings();
    await (db.update(db.settings)..where((t) => t.id.equals(row.id))).write(
      const SettingsCompanion(smsPermissionPromptDismissed: Value(true)),
    );
    if (!mounted) return;
    state = state.copyWith(permissionPromptDismissed: true);
  }

  void markPendingChanged() {
    if (!mounted) return;
    unawaited(refreshStatus().catchError((_) {}));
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
  final bool readSmsGranted;
  final bool notificationPermissionGranted;
  final String receiveStatus;
  final String readStatus;
  final int pendingCount;
  final int deadLetterCount;
  final SmsIntegrationStatus status;
  final SmsSyncProgress syncProgress;
  final DateTime? lastSyncAt;
  final int lastImportedCount;
  final int lastSkippedCount;
  final int lastReviewCount;
  final bool permissionPromptDismissed;

  const SmsIntegrationState({
    this.smsEnabled = false,
    this.smsPermissionGranted = false,
    this.readSmsGranted = false,
    this.notificationPermissionGranted = true,
    this.receiveStatus = 'notRequested',
    this.readStatus = 'notRequested',
    this.pendingCount = 0,
    this.deadLetterCount = 0,
    this.status = SmsIntegrationStatus.disabled,
    this.syncProgress = const SmsSyncProgress(),
    this.lastSyncAt,
    this.lastImportedCount = 0,
    this.lastSkippedCount = 0,
    this.lastReviewCount = 0,
    this.permissionPromptDismissed = false,
  });

  SmsIntegrationState copyWith({
    bool? smsEnabled,
    bool? smsPermissionGranted,
    bool? readSmsGranted,
    bool? notificationPermissionGranted,
    String? receiveStatus,
    String? readStatus,
    int? pendingCount,
    int? deadLetterCount,
    SmsIntegrationStatus? status,
    SmsSyncProgress? syncProgress,
    DateTime? lastSyncAt,
    int? lastImportedCount,
    int? lastSkippedCount,
    int? lastReviewCount,
    bool? permissionPromptDismissed,
  }) {
    return SmsIntegrationState(
      smsEnabled: smsEnabled ?? this.smsEnabled,
      smsPermissionGranted: smsPermissionGranted ?? this.smsPermissionGranted,
      readSmsGranted: readSmsGranted ?? this.readSmsGranted,
      notificationPermissionGranted:
          notificationPermissionGranted ?? this.notificationPermissionGranted,
      receiveStatus: receiveStatus ?? this.receiveStatus,
      readStatus: readStatus ?? this.readStatus,
      pendingCount: pendingCount ?? this.pendingCount,
      deadLetterCount: deadLetterCount ?? this.deadLetterCount,
      status: status ?? this.status,
      syncProgress: syncProgress ?? this.syncProgress,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      lastImportedCount: lastImportedCount ?? this.lastImportedCount,
      lastSkippedCount: lastSkippedCount ?? this.lastSkippedCount,
      lastReviewCount: lastReviewCount ?? this.lastReviewCount,
      permissionPromptDismissed:
          permissionPromptDismissed ?? this.permissionPromptDismissed,
    );
  }
}

final smsIntegrationNotifierProvider =
    StateNotifierProvider<SmsIntegrationNotifier, SmsIntegrationState>(
  (ref) => SmsIntegrationNotifier(ref),
);

/// The SMS integration service provider (initialized lazily).
final smsIntegrationServiceProvider = Provider<SmsIntegrationService>((ref) {
  final registry = SmsParserRegistry();
  final service = SmsIntegrationService(ref, registry);
  // Initialize listening when the service is first created.
  unawaited(service.init());
  return service;
});
