import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/security/biometric_service.dart';
import 'package:salarywise_ai/core/security/pin_service.dart';
import 'package:salarywise_ai/core/services/secure_storage_service.dart';
import 'package:salarywise_ai/features/auth/providers/auth_providers.dart';
import 'package:salarywise_ai/features/sms_integration/awash_bank_parser.dart';
import 'package:salarywise_ai/features/sms_integration/cbe_parser.dart';
import 'package:salarywise_ai/features/sms_integration/sms_parser.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction_processor.dart';
import 'package:salarywise_ai/features/sms_integration/telebirr_parser.dart';

class _FakeBiometricGateway implements BiometricAuthGateway {
  bool supported = true;
  bool canCheck = true;
  List<BiometricType> types = [BiometricType.fingerprint];
  bool authResult = true;
  PlatformException? exceptionToThrow;

  @override
  Future<bool> isDeviceSupported() async => supported;

  @override
  Future<bool> canCheckBiometrics() async => canCheck;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => types;

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return authResult;
  }
}

class _InMemorySecureStorage extends SecureStorageService {
  _InMemorySecureStorage() : super.forTesting();
}

void main() {
  group('SmsTransactionProcessor (auto-confirm, attention, accounting)', () {
    late SalaryWiseDatabase db;
    const processor = SmsTransactionProcessor();

    setUp(() {
      db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('CBE outgoing transfer auto-confirms expense and separates fees',
        () async {
      final parser = CbeSmsParser();
      const msg =
          'Dear Customer, You have successfully transferred ETB 500.00 from account 1000****1234 to account 1000****5678 (Abebe Kebede). Service charge of ETB 5.00 and VAT (15%) of ETB 0.75 with total of ETB 505.75. Your current balance is ETB 2,000.00.';
      final parsed = parser.parse('CBE', msg, receivedAt: DateTime(2026, 6, 10))!;
      final pending = SmsTransaction.fromParsed(parsed, 'sms-1');

      final report = await processor.process(
        db: db,
        parsed: parsed,
        parser: parser,
        pending: pending,
        rawBody: msg,
      );

      expect(report.result, SmsAutoProcessResult.autoConfirmedExpense);
      final expenses = await db.getAllExpenses();
      // Principal (500.00 ETB = 50000) + separate Fee/VAT (5.75 ETB = 575)
      expect(expenses.length, 2);
      expect(expenses.any((e) => e.amount == 50000), isTrue);
      expect(expenses.any((e) => e.amount == 575), isTrue);

      final row = await db.getSmsPendingById('sms-1');
      expect(row?.status, 'confirmed');
      expect(row?.autoConfirmed, isTrue);
    });

    test('Telebirr outgoing payment auto-confirms once and blocks duplicates',
        () async {
      final parser = TelebirrSmsParser();
      const msg =
          'You have transferred ETB 250.00 to Abebe Bikila (251911223344) on 2026-12-20 10:15:00. Your transaction number is TXN2001. The service fee is ETB 2.00. Your current balance is ETB 1,500.00.';
      final parsed =
          parser.parse('Telebirr', msg, receivedAt: DateTime(2026, 12, 20))!;

      final first = await processor.process(
        db: db,
        parsed: parsed,
        parser: parser,
        pending: SmsTransaction.fromParsed(parsed, 'sms-t1'),
        rawBody: msg,
      );
      final second = await processor.process(
        db: db,
        parsed: parsed,
        parser: parser,
        pending: SmsTransaction.fromParsed(parsed, 'sms-t2'),
        rawBody: msg,
      );

      expect(first.result, SmsAutoProcessResult.autoConfirmedExpense);
      expect(
        second.result,
        anyOf(SmsAutoProcessResult.duplicate,
            SmsAutoProcessResult.alreadyProcessed),
      );
      final expenses = await db.getAllExpenses();
      // 1 principal + 1 fee row only
      expect(expenses.length, 2);
    });

    test('Awash Bank interbank transfer separates charge, VAT, and EDRRF',
        () async {
      final parser = AwashBankParser();
      const msg =
          'Dear Customer, You have transferred to other bank ETB 2,100 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 13.65 VAT: 2.05 EDRRF 0.69 ETB. Your available Balance is ETB 3,016.34.';
      final parsed = parser.parse('AwashBank', msg,
          receivedAt: DateTime(2026, 6, 11))!;

      final report = await processor.process(
        db: db,
        parsed: parsed,
        parser: parser,
        pending: SmsTransaction.fromParsed(parsed, 'sms-aw1'),
        rawBody: msg,
      );

      expect(report.result, SmsAutoProcessResult.autoConfirmedExpense);
      final expenses = await db.getAllExpenses();
      expect(expenses.any((e) => e.amount == 210000), isTrue);
      // 1365 + 205 + 69 = 1639
      expect(expenses.any((e) => e.amount == 1639), isTrue);
    });

    test('Incoming transfer is NOT auto-classified as salary without salary evidence',
        () async {
      final parser = TelebirrSmsParser();
      const msg =
          'You have received ETB 1,000.00 by transaction number TXN3001 on 2026-12-25 11:22:14 from Commercial Bank of Ethiopia to your telebirr Account 251934046279 - Test User. Your current balance is ETB 1,015.31.';
      final parsed =
          parser.parse('Telebirr', msg, receivedAt: DateTime(2026, 12, 25))!;

      final report = await processor.process(
        db: db,
        parsed: parsed,
        parser: parser,
        pending: SmsTransaction.fromParsed(parsed, 'sms-inc1'),
        rawBody: msg,
      );

      expect(report.result, SmsAutoProcessResult.autoConfirmedIncome);
      expect(report.suggestedClassification, 'other_income');
      final incomes = await db.getAllIncome();
      expect(incomes.length, 1);
      expect(incomes.first.incomeType, 'other');
    });

    test('Known own-account transfer is excluded from income and expenses',
        () async {
      final parser = CbeSmsParser();
      const msg =
          'Dear Customer, You have successfully transferred ETB 1,000.00 from account 1000****1111 to account 1000****2222 (Own Account). Your current balance is ETB 4,000.00.';
      final parsed =
          parser.parse('CBE', msg, receivedAt: DateTime(2026, 6, 12))!;

      final report = await processor.process(
        db: db,
        parsed: parsed,
        parser: parser,
        pending: SmsTransaction.fromParsed(parsed, 'sms-own1'),
        rawBody: msg,
        knownOwnAccounts: {'1000****1111', '1000****2222'},
      );

      expect(report.result, SmsAutoProcessResult.autoConfirmedTransfer);
      expect((await db.getAllExpenses()), isEmpty);
      expect((await db.getAllIncome()), isEmpty);
      expect((await db.getAllOwnAccountTransfers()).length, 1);
    });

    test('Failed or pending transaction goes to Attention', () async {
      final parser = TelebirrSmsParser();
      const msg =
          'Your transfer of ETB 300.00 to Abebe (251911223344) on 2026-12-20 10:15:00 failed due to insufficient balance.';
      final parsed = ParsedSmsTransaction(
        provider: 'telebirr',
        amountMinor: 30000,
        currency: 'ETB',
        direction: SmsTransactionDirection.debit,
        type: SmsTransactionType.failedTransaction,
        transactionDate: DateTime(2026, 12, 20),
        confidence: 0.9,
      );

      final report = await processor.process(
        db: db,
        parsed: parsed,
        parser: parser,
        pending: SmsTransaction.fromParsed(parsed, 'sms-fail1'),
        rawBody: msg,
      );

      expect(report.result, SmsAutoProcessResult.needsAttention);
      expect((await db.getAllExpenses()), isEmpty);
      expect((await db.getPendingSmsTransactions()).length, 1);
    });

    test('Disabling autoConfirmOutgoingExpenses routes outgoing SMS to Attention',
        () async {
      await db.upsertSettings(
          const SettingsCompanion(autoConfirmOutgoingExpenses: Value(false)));
      final parser = TelebirrSmsParser();
      const msg =
          'You have transferred ETB 150.00 to Cafe (251911223344) on 2026-12-20 10:15:00. Your transaction number is TXN9001.';
      final parsed =
          parser.parse('Telebirr', msg, receivedAt: DateTime(2026, 12, 20))!;

      final report = await processor.process(
        db: db,
        parsed: parsed,
        parser: parser,
        pending: SmsTransaction.fromParsed(parsed, 'sms-manual1'),
        rawBody: msg,
      );

      expect(report.result, SmsAutoProcessResult.needsAttention);
      expect((await db.getAllExpenses()), isEmpty);
    });
  });

  group('BiometricService & AppLockController', () {
    late _FakeBiometricGateway gateway;
    late _InMemorySecureStorage storage;
    late BiometricService biometricService;

    setUp(() {
      gateway = _FakeBiometricGateway();
      storage = _InMemorySecureStorage();
      biometricService = BiometricService(gateway: gateway, storage: storage);
    });

    test('detects available, notEnrolled, and unavailable states', () async {
      expect(await biometricService.checkAvailability(),
          BiometricAvailability.available);

      gateway.types = [];
      expect(await biometricService.checkAvailability(),
          BiometricAvailability.notEnrolled);

      gateway.supported = false;
      expect(await biometricService.checkAvailability(),
          BiometricAvailability.unavailable);
    });

    test('activation enables biometrics only after OS authentication succeeds',
        () async {
      gateway.authResult = false;
      final failRes = await biometricService.authenticateForActivation();
      expect(failRes.success, isFalse);
      expect(await biometricService.isEnabled(), isFalse);

      gateway.authResult = true;
      final okRes = await biometricService.authenticateForActivation();
      expect(okRes.success, isTrue);
      expect(await biometricService.isEnabled(), isTrue);
    });

    test('enrollment removal invalidates biometric setting and preserves PIN fallback',
        () async {
      await biometricService.setEnabled(true);
      gateway.exceptionToThrow = PlatformException(code: 'NotEnrolled');

      final res = await biometricService.authenticateWithResult();
      expect(res.success, isFalse);
      expect(res.enrollmentChangedOrInvalidated, isTrue);
      expect(await biometricService.isEnabled(), isFalse);
    });

    test('auto-lock locks after background timeout elapses', () async {
      final controller =
          AppLockController(PinService(storage: storage), biometricService);
      await controller.setAutoLockTimeoutSeconds(30);
      // Simulate unlocked state with biometric enabled
      await biometricService.setEnabled(true);
      await controller.load();
      await controller.unlockWithBiometrics();
      expect(controller.state.unlocked, isTrue);

      final t0 = DateTime(2026, 6, 1, 12, 0, 0);
      controller.handleAppPaused(t0);
      // 10s elapsed < 30s -> stays unlocked
      expect(
        controller.handleAppResumed(t0.add(const Duration(seconds: 10))),
        isFalse,
      );
      expect(controller.state.unlocked, isTrue);

      // 45s elapsed >= 30s -> locks
      controller.handleAppPaused(t0);
      expect(
        controller.handleAppResumed(t0.add(const Duration(seconds: 45))),
        isTrue,
      );
      expect(controller.state.unlocked, isFalse);
    });
  });
}
