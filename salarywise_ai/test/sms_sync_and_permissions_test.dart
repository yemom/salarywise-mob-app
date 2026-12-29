import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/features/sms_integration/parser_registry.dart';
import 'package:salarywise_ai/features/sms_integration/sms_integration_service.dart';

class FakeSmsNativeGateway implements SmsNativeGateway {
  bool enabled = true;
  bool receiveGranted = true;
  bool readGranted = true;
  String receiveStatus = 'granted';
  String readStatus = 'granted';
  List<Map<String, dynamic>> inboxMessages = [];
  List<Map<String, dynamic>> pendingQueue = [];
  final List<String> ackedKeys = [];
  final StreamController<Map<String, dynamic>?> _streamController =
      StreamController<Map<String, dynamic>?>.broadcast();
  DateTime? lastReadSince;

  @override
  Future<bool> isSmsEnabled() async => enabled;

  @override
  Future<void> setSmsEnabled(bool value) async {
    enabled = value;
  }

  @override
  Future<bool> checkPermission() async => receiveGranted;

  @override
  Future<Map<String, dynamic>> getPermissionStatus() async => {
        'granted': receiveGranted,
        'status': receiveStatus,
        'canReadInbox': readGranted,
        'canReceiveNew': receiveGranted,
        'readGranted': readGranted,
        'receiveGranted': receiveGranted,
        'receiveStatus': receiveStatus,
        'readStatus': readStatus,
        'notificationGranted': true,
      };

  @override
  Future<List<Map<String, dynamic>>> drainPendingSms() async =>
      List<Map<String, dynamic>>.from(pendingQueue);

  @override
  Future<void> ackSms(String key) async {
    ackedKeys.add(key);
    pendingQueue.removeWhere((e) => e['key'] == key);
  }

  @override
  Future<List<Map<String, dynamic>>> readInbox({
    int limit = 300,
    DateTime? since,
    bool ascending = false,
  }) async {
    lastReadSince = since;
    final sinceMs = since?.millisecondsSinceEpoch ?? 0;
    final filtered = inboxMessages
        .where((m) => ((m['timestamp'] as num?)?.toInt() ?? 0) >= sinceMs)
        .toList();
    filtered.sort((a, b) {
      final tsA = (a['timestamp'] as num?)?.toInt() ?? 0;
      final tsB = (b['timestamp'] as num?)?.toInt() ?? 0;
      return ascending ? tsA.compareTo(tsB) : tsB.compareTo(tsA);
    });
    return filtered.take(limit).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getSupportedProviders() async => const [];

  @override
  Stream<Map<String, dynamic>?> get smsStream => _streamController.stream;

  void emitIncoming(Map<String, dynamic> msg) {
    _streamController.add(msg);
  }

  Future<void> dispose() => _streamController.close();
}

void main() {
  late SalaryWiseDatabase db;
  late FakeSmsNativeGateway gateway;
  late ProviderContainer container;
  late SmsIntegrationService service;

  setUp(() {
    db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
    gateway = FakeSmsNativeGateway();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        smsIntegrationNotifierProvider.overrideWith(
          (ref) => SmsIntegrationNotifier(ref, nativeGateway: gateway),
        ),
        smsIntegrationServiceProvider.overrideWith(
          (ref) => SmsIntegrationService(
            ref,
            SmsParserRegistry(),
            nativeGateway: gateway,
          ),
        ),
      ],
    );
    service = container.read(smsIntegrationServiceProvider);
  });

  tearDown(() async {
    await service.dispose();
    await gateway.dispose();
    container.dispose();
    await db.close();
  });

  group('Permission handling', () {
    test('detects granted, denied, permanentlyDenied, and revoked states',
        () async {
      final notifier = container.read(smsIntegrationNotifierProvider.notifier);

      // Granted on startup
      await notifier.refreshStatus();
      var state = container.read(smsIntegrationNotifierProvider);
      expect(state.smsPermissionGranted, isTrue);
      expect(state.readSmsGranted, isTrue);
      expect(state.status, SmsIntegrationStatus.enabled);

      // Denied
      gateway.receiveGranted = false;
      gateway.readGranted = false;
      gateway.receiveStatus = 'denied';
      gateway.readStatus = 'denied';
      await notifier.refreshStatus();
      state = container.read(smsIntegrationNotifierProvider);
      expect(state.smsPermissionGranted, isFalse);
      expect(state.readSmsGranted, isFalse);
      expect(state.status, SmsIntegrationStatus.permissionDenied);

      // Permanently denied
      gateway.receiveStatus = 'permanentlyDenied';
      gateway.readStatus = 'permanentlyDenied';
      await notifier.refreshStatus();
      state = container.read(smsIntegrationNotifierProvider);
      expect(state.receiveStatus, 'permanentlyDenied');
      expect(state.readStatus, 'permanentlyDenied');

      // Revoked while closed -> detected on next refresh
      gateway.receiveGranted = true;
      gateway.receiveStatus = 'granted';
      await notifier.refreshStatus();
      expect(
        container.read(smsIntegrationNotifierProvider).smsPermissionGranted,
        isTrue,
      );
      gateway.receiveGranted = false;
      gateway.receiveStatus = 'denied';
      await notifier.refreshStatus();
      expect(
        container.read(smsIntegrationNotifierProvider).smsPermissionGranted,
        isFalse,
      );
    });
  });

  group('SMS synchronization', () {
    const telebirrMsg1 =
        'You have transferred ETB 250.00 to Abebe Bikila (251911223344) on 2026-12-20 10:15:00. Your transaction number is TXN1001. The service fee is ETB 2.00. Your current balance is ETB 1,500.00.';
    const telebirrMsg2 =
        'You have received ETB 1,200.00 by transaction number TXN1002 on 2026-12-21 09:00:00 from Commercial Bank of Ethiopia to your telebirr Account 251911223344 - Test User. Your current balance is ETB 2,700.00.';
    const otpMsg = 'Your verification code is 482910. Do not share it.';
    const unsupportedMsg = 'Hello, are we meeting at 5pm?';

    test('first sync imports eligible SMS, skips OTP/unsupported, saves checkpoint',
        () async {
      final t1 = DateTime(2026, 12, 20, 10, 15).millisecondsSinceEpoch;
      final t2 = DateTime(2026, 12, 21, 9, 0).millisecondsSinceEpoch;
      gateway.inboxMessages = [
        {'id': '1', 'sender': 'Telebirr', 'body': telebirrMsg1, 'timestamp': t1},
        {'id': '2', 'sender': 'Auth', 'body': otpMsg, 'timestamp': t1 + 1000},
        {
          'id': '3',
          'sender': 'Friend',
          'body': unsupportedMsg,
          'timestamp': t1 + 2000
        },
        {'id': '4', 'sender': 'Telebirr', 'body': telebirrMsg2, 'timestamp': t2},
      ];

      final result = await service.syncInbox(
        now: DateTime(2026, 12, 22),
        triggerAnalysis: false,
      );

      expect(result['scanned'], 4);
      expect(result['imported'], 2);
      expect(result['skipped'], 2);

      final settings = await db.ensureSettings();
      expect(settings.smsSyncCheckpointMs, t2);
      expect(settings.lastSmsImportedCount, 2);

      // Subsequent incremental sync with same messages does not duplicate
      final second = await service.syncInbox(
        now: DateTime(2026, 12, 22, 1),
        triggerAnalysis: false,
      );
      expect(second['imported'], 0);
      expect(second['duplicates'], 1);
      expect((await db.select(db.smsPendingTransactions).get()).length, 2);
      expect((await db.getAllExpenses()).any((e) => e.amount == 25000), isTrue);
      expect((await db.getAllIncome()).any((i) => i.amount == 120000), isTrue);
    });

    test('empty inbox updates checkpoint without errors', () async {
      gateway.inboxMessages = [];
      final now = DateTime(2026, 12, 22, 12);
      final result = await service.syncInbox(now: now, triggerAnalysis: false);
      expect(result['scanned'], 0);
      expect(result['imported'], 0);
      final settings = await db.ensureSettings();
      expect(settings.smsSyncCheckpointMs, now.millisecondsSinceEpoch);
    });

    test('sync aborts safely when READ_SMS is denied', () async {
      gateway.readGranted = false;
      gateway.readStatus = 'denied';
      final result = await service.syncInbox(triggerAnalysis: false);
      expect(result['imported'], 0);
      expect(
        container.read(smsIntegrationNotifierProvider).syncProgress.phase,
        SmsSyncPhase.error,
      );
    });

    test('drains natively persisted incoming SMS and acks after DB write',
        () async {
      final ts = DateTime(2026, 12, 22, 14).millisecondsSinceEpoch;
      gateway.pendingQueue = [
        {
          'key': 'Telebirr|$ts|123',
          'sender': 'Telebirr',
          'body': telebirrMsg1,
          'timestamp': ts,
        }
      ];

      await service.drainNow();
      expect(gateway.ackedKeys, contains('Telebirr|$ts|123'));
      expect((await db.select(db.smsPendingTransactions).get()).length, 1);
      expect((await db.getAllExpenses()).any((e) => e.amount == 25000), isTrue);
    });
  });
}
