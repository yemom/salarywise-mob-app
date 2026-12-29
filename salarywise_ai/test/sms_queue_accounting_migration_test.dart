import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/analysis/financial_context_assembler.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/notifications/local_notification_engine.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/core/services/notification_service.dart';
import 'package:salarywise_ai/features/sms_integration/parser_registry.dart';
import 'package:salarywise_ai/features/sms_integration/sms_integration_service.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction_store.dart';

class FakeNativeGateway implements SmsNativeGateway {
  bool enabled = true;
  final List<Map<String, dynamic>> queue = [];
  final List<String> ackedKeys = [];
  final StreamController<Map<String, dynamic>?> streamController =
      StreamController<Map<String, dynamic>?>.broadcast();

  @override
  Future<bool> isSmsEnabled() async => enabled;

  @override
  Future<void> setSmsEnabled(bool value) async => enabled = value;

  @override
  Future<bool> checkPermission() async => true;

  @override
  Future<Map<String, dynamic>> getPermissionStatus() async =>
      {'granted': true, 'receiveGranted': true, 'readGranted': false};

  @override
  Future<List<Map<String, dynamic>>> drainPendingSms() async =>
      List<Map<String, dynamic>>.from(queue);

  @override
  Future<void> ackSms(String key) async {
    ackedKeys.add(key);
    queue.removeWhere((e) => e['key'] == key);
  }

  @override
  Future<List<Map<String, dynamic>>> readInbox({
    int limit = 300,
    DateTime? since,
    bool ascending = false,
  }) async =>
      const [];

  @override
  Future<List<Map<String, dynamic>>> getSupportedProviders() async => const [];

  @override
  Stream<Map<String, dynamic>?> get smsStream => streamController.stream;
}

class _FakePresenter implements NotificationPresenter {
  final List<String> shownTitles = [];
  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String channelId = 'general',
  }) async {
    shownTitles.add(title);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const sampleBankSender = 'AwashBank';
  const sampleBankSms =
      'Dear Customer, You have transferred to other bank ETB 2,100 To 1000112233445 (SAMPLE RECIPIENT NAME) In Commercial Bank of Ethiopia with charge of 13.65 VAT: 2.05 EDRRF 0.69 ETB. Your available Balance is ETB 3,016.34. Receipt Link: https://example.invalid/receipt/redacted. Contact Center 8980.';

  late SalaryWiseDatabase db;
  late FakeNativeGateway gateway;
  late ProviderContainer container;
  late SmsIntegrationService service;

  setUp(() async {
    db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
    await db.insertExpenseCategory(ExpenseCategoriesCompanion.insert(
      name: 'Other',
      icon: const Value('category'),
      color: const Value('#64748B'),
      isDefault: const Value(true),
    ));
    gateway = FakeNativeGateway();
    final testSmsServiceProvider = Provider<SmsIntegrationService>((ref) {
      return SmsIntegrationService(
        ref,
        SmsParserRegistry(),
        nativeGateway: gateway,
        maxRetries: 3,
        baseRetryDelay: const Duration(milliseconds: 1),
      );
    });
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
    ]);
    service = container.read(testSmsServiceProvider);
  });

  tearDown(() async {
    await service.dispose();
    await gateway.streamController.close();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    container.dispose();
    await db.close();
  });

  test('startup/resume drain persists SMS in Drift before acking native queue',
      () async {
    gateway.queue.add({
      'key': 'AWASH|1000|1',
      'sender': sampleBankSender,
      'body': sampleBankSms,
      'timestamp': DateTime(2026, 12, 20, 10, 0).millisecondsSinceEpoch,
    });

    await service.init();

    expect(gateway.ackedKeys, contains('AWASH|1000|1'));
    expect(gateway.queue, isEmpty);
    final rows = await db.select(db.smsPendingTransactions).get();
    expect(rows.length, 1);
    expect(rows.first.amountMinor, 210000);
    final expenses = await db.getAllExpenses();
    expect(expenses.any((e) => e.amount == 210000), isTrue);
  });

  test('duplicate live + queued + concurrent drain produces single record',
      () async {
    final item = {
      'key': 'AWASH|2000|2',
      'sender': sampleBankSender,
      'body': sampleBankSms,
      'timestamp': DateTime(2026, 12, 20, 10, 5).millisecondsSinceEpoch,
    };
    gateway.queue.add(item);

    await service.init();
    // Simulate duplicate live event and simultaneous drain calls
    gateway.streamController.add(item);
    await Future.wait([
      service.drainNow(),
      service.drainNow(),
      service.drainNow(),
    ]);

    final rows = await db.select(db.smsPendingTransactions).get();
    expect(rows.length, 1);
    final principalExpenses =
        (await db.getAllExpenses()).where((e) => e.amount == 210000).toList();
    expect(principalExpenses.length, 1);
  });

  test('OTP and unsupported provider are acked without creating transactions',
      () async {
    gateway.queue.addAll([
      {
        'key': 'OTP|1',
        'sender': 'CBE',
        'body': 'Your verification code is 482910. Do not share OTP.',
        'timestamp': 1000,
      },
      {
        'key': 'UNKNOWN|2',
        'sender': 'RandomFriend',
        'body': 'Hey, are we meeting for lunch today?',
        'timestamp': 2000,
      },
    ]);

    await service.drainNow();

    expect(gateway.ackedKeys, containsAll(['OTP|1', 'UNKNOWN|2']));
    expect(await service.getPending(), isEmpty);
  });

  test('parse failure retries up to limit then moves to dead-letter and acks',
      () async {
    const unparseableAwash =
        'Dear Customer, You have transferred to other bank ETB 0.00 To 1000112233445 (SAMPLE) In Commercial Bank of Ethiopia with charge of 0.00.';
    const key = 'AWASH|FAIL|1';
    final t0 = DateTime(2026, 12, 20, 12, 0);

    // Attempt 1 -> parseFailed, NOT acked
    final r1 = await service.processQueueItem(
      sender: sampleBankSender,
      body: unparseableAwash,
      timestamp: t0.millisecondsSinceEpoch,
      nativeQueueKey: key,
      now: t0,
    );
    expect(r1.outcome, SmsProcessingOutcome.parseFailed);
    expect(r1.shouldAck, isFalse);

    // Attempt 2 (after backoff) -> parseFailed, NOT acked
    final t1 = t0.add(const Duration(seconds: 5));
    final r2 = await service.processQueueItem(
      sender: sampleBankSender,
      body: unparseableAwash,
      timestamp: t0.millisecondsSinceEpoch,
      nativeQueueKey: key,
      now: t1,
    );
    expect(r2.outcome, SmsProcessingOutcome.parseFailed);
    expect(r2.shouldAck, isFalse);

    // Attempt 3 -> transitions to dead_letter -> acked from native queue
    final t2 = t1.add(const Duration(seconds: 20));
    final r3 = await service.processQueueItem(
      sender: sampleBankSender,
      body: unparseableAwash,
      timestamp: t0.millisecondsSinceEpoch,
      nativeQueueKey: key,
      now: t2,
    );
    expect(r3.outcome, SmsProcessingOutcome.permanentlyRejected);
    expect(r3.shouldAck, isTrue);

    final deadLetters = await service.getDeadLetters();
    expect(deadLetters.length, 1);
    expect(deadLetters.first.processingStatus, 'dead_letter');
    expect(deadLetters.first.needsManualReview, isTrue);
    expect(deadLetters.first.retryCount, 3);

    // Dismiss dead letter
    await service.dismissDeadLetter(deadLetters.first.id);
    expect(await service.getDeadLetters(), isEmpty);
  });

  test('failed DB persistence returns temporarilyFailed and does NOT ack',
      () async {
    await db.close(); // force DB error
    final res = await service.processQueueItem(
      sender: sampleBankSender,
      body: sampleBankSms,
      timestamp: 1000,
      nativeQueueKey: 'AWASH|DBERR|1',
    );
    expect(res.outcome, SmsProcessingOutcome.temporarilyFailed);
    expect(res.shouldAck, isFalse);

    // Reopen fresh DB for tearDown
    db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
  });

  test('own-account transfer is excluded from income/expense and records fee',
      () async {
    final tx = SmsTransaction(
      id: 'tx-own-1',
      provider: 'cbe',
      senderId: 'CBE',
      transactionReference: 'FT999OWN',
      amountMinor: 500000,
      currency: 'ETB',
      direction: 'debit',
      type: 'moneyTransfer',
      transactionDate: DateTime(2026, 12, 20),
      sourceAccount: '1000***111',
      destinationAccount: '1000***222',
      feeMinor: 1500,
      totalFeesMinor: 1500,
      confidence: 0.9,
      createdAt: DateTime(2026, 12, 20),
    );
    await SmsTransactionStore.instance.addIfUnique(tx, db: db);

    final res = await service.confirmAsOwnTransfer(
      tx,
      sourceAccount: '1000***111',
      destinationAccount: '1000***222',
      feeMinor: 1500,
      feeCategoryId: 1,
    );
    expect(res, SmsConfirmResult.confirmed);

    final incomes = await db.getAllIncome();
    final expenses = await db.getAllExpenses();
    final transfers = await db.getAllOwnAccountTransfers();
    expect(incomes, isEmpty);
    expect(transfers.length, 1);
    expect(transfers.first.amountMinor, 500000);
    // Only the 15.00 ETB fee is recorded as an expense, not the 5,000.00 principal
    expect(expenses.length, 1);
    expect(expenses.first.amount, 1500);
  });

  test('refund links to original expense, prevents over-refund, and reduces net expense',
      () async {
    final expId = await db.insertExpense(ExpensesCompanion.insert(
      title: 'Online Order',
      amount: 10000,
      categoryId: 1,
      date: DateTime(2026, 12, 18),
      paymentMethod: 'bankTransfer',
    ));

    final refundTx = SmsTransaction(
      id: 'tx-ref-1',
      provider: 'cbe',
      transactionReference: 'REF123',
      amountMinor: 4000,
      currency: 'ETB',
      direction: 'credit',
      type: 'refund',
      transactionDate: DateTime(2026, 12, 19),
      confidence: 0.9,
      createdAt: DateTime(2026, 12, 19),
    );
    await SmsTransactionStore.instance.addIfUnique(refundTx, db: db);

    final r1 = await service.confirmAsAdjustment(
      refundTx,
      adjustmentType: 'refund',
      originalLedgerType: 'expense',
      originalLedgerId: expId,
    );
    expect(r1, SmsConfirmResult.confirmed);

    // Excessive second refund (> remaining 6000) must fail validation
    final overRefund = SmsTransaction(
      id: 'tx-ref-2',
      provider: 'cbe',
      transactionReference: 'REF124',
      amountMinor: 7000,
      currency: 'ETB',
      direction: 'credit',
      type: 'refund',
      transactionDate: DateTime(2026, 12, 20),
      confidence: 0.9,
      createdAt: DateTime(2026, 12, 20),
    );
    await SmsTransactionStore.instance.addIfUnique(overRefund, db: db);
    final r2 = await service.confirmAsAdjustment(
      overRefund,
      adjustmentType: 'refund',
      originalLedgerType: 'expense',
      originalLedgerId: expId,
    );
    expect(r2, SmsConfirmResult.validationFailed);

    // FinancialContextAssembler must reflect net expense (10000 - 4000 = 6000)
    final ctx = await FinancialContextAssembler.fromDatabase(db,
        now: DateTime(2026, 12, 21));
    expect(ctx.expenses.length, 1);
    expect(ctx.expenses.first.amountMinor, 6000);
  });

  test('cross-source dedupKey prevents duplicate manual/sync/SMS inserts',
      () async {
    final first = await db.insertExpenseIdempotent(ExpensesCompanion.insert(
      title: 'Coffee',
      amount: 1500,
      categoryId: 1,
      date: DateTime(2026, 12, 20),
      paymentMethod: 'cash',
      dedupKey: const Value('cbe|FT111|1500|debit'),
    ));
    final second = await db.insertExpenseIdempotent(ExpensesCompanion.insert(
      title: 'Coffee',
      amount: 1500,
      categoryId: 1,
      date: DateTime(2026, 12, 20),
      paymentMethod: 'cash',
      dedupKey: const Value('cbe|FT111|1500|debit'),
    ));
    expect(first, isNotNull);
    expect(second, isNull);
  });

  test('database migration from v3 to v4 preserves existing data', () async {
    final migratedDb = SalaryWiseDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
      CREATE TABLE users (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, email TEXT NOT NULL, salary_amount INTEGER NOT NULL, salary_payment_date INTEGER NOT NULL, currency TEXT NOT NULL DEFAULT 'ETB', created_at INTEGER NOT NULL);
      CREATE TABLE income (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, amount INTEGER NOT NULL, category TEXT NOT NULL, date INTEGER NOT NULL, description TEXT, income_type TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'received', created_at INTEGER NOT NULL);
      CREATE TABLE expense_categories (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, icon_name TEXT NOT NULL, color_hex TEXT NOT NULL, is_default INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE expenses (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, amount INTEGER NOT NULL, category_id INTEGER NOT NULL, date INTEGER NOT NULL, payment_method TEXT NOT NULL, description TEXT, is_recurring INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL);
      CREATE TABLE savings (id INTEGER PRIMARY KEY AUTOINCREMENT, amount INTEGER NOT NULL, date INTEGER NOT NULL, description TEXT, goal_id INTEGER, created_at INTEGER NOT NULL);
      CREATE TABLE savings_goals (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, target_amount INTEGER NOT NULL, current_amount INTEGER NOT NULL DEFAULT 0, deadline INTEGER, status TEXT NOT NULL DEFAULT 'active', created_at INTEGER NOT NULL);
      CREATE TABLE budgets (id INTEGER PRIMARY KEY AUTOINCREMENT, category_name TEXT NOT NULL, allocated_amount INTEGER NOT NULL, period_start INTEGER NOT NULL, period_end INTEGER NOT NULL, created_at INTEGER NOT NULL);
      CREATE TABLE financial_analysis (id INTEGER PRIMARY KEY AUTOINCREMENT, analysis_date INTEGER NOT NULL, period_start INTEGER NOT NULL, period_end INTEGER NOT NULL, total_income INTEGER NOT NULL, total_expenses INTEGER NOT NULL, available_balance INTEGER NOT NULL, average_daily_spending INTEGER NOT NULL, predicted_expenses INTEGER NOT NULL, predicted_end_balance INTEGER NOT NULL, predicted_depletion_date INTEGER, financial_risk_level TEXT NOT NULL, analysis_summary TEXT);
      CREATE TABLE app_notifications (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, message TEXT NOT NULL, notification_type TEXT NOT NULL, is_read INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL);
      CREATE TABLE settings (id INTEGER PRIMARY KEY AUTOINCREMENT, currency TEXT NOT NULL DEFAULT 'ETB', theme_mode TEXT NOT NULL DEFAULT 'system', notification_enabled INTEGER NOT NULL DEFAULT 1, warning_threshold INTEGER NOT NULL DEFAULT 70, critical_threshold INTEGER NOT NULL DEFAULT 95, biometric_enabled INTEGER NOT NULL DEFAULT 0, cloud_a_i_enabled INTEGER NOT NULL DEFAULT 0, monthly_savings_target INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE pending_operations (id INTEGER PRIMARY KEY AUTOINCREMENT, client_id TEXT NOT NULL UNIQUE, entity_type TEXT NOT NULL, action TEXT NOT NULL, payload TEXT NOT NULL, local_id INTEGER, server_id INTEGER, status TEXT NOT NULL DEFAULT 'pending', retry_count INTEGER NOT NULL DEFAULT 0, error_message TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL);
      CREATE TABLE sms_pending_transactions (id TEXT PRIMARY KEY NOT NULL, provider_id TEXT NOT NULL, sender TEXT NOT NULL, transaction_reference TEXT, direction TEXT NOT NULL, transaction_type TEXT NOT NULL, amount_minor INTEGER NOT NULL, service_fee_minor INTEGER, vat_minor INTEGER, additional_fees_minor INTEGER, total_deducted_minor INTEGER, balance_minor INTEGER, currency TEXT NOT NULL DEFAULT 'ETB', counterparty TEXT, account_identifier TEXT, transaction_date INTEGER NOT NULL, received_at INTEGER, description TEXT, confidence REAL NOT NULL DEFAULT 0.0, status TEXT NOT NULL DEFAULT 'pending', dedup_key TEXT NOT NULL UNIQUE, raw_message TEXT, validation_warnings TEXT NOT NULL DEFAULT '[]', confirmed_ledger_type TEXT, confirmed_ledger_id INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL);
      PRAGMA user_version = 3;
      INSERT INTO income (title, amount, category, date, income_type, status, created_at) VALUES ('Salary', 1500000, 'salary', 1700000000, 'salary', 'received', 1700000000);
      INSERT INTO sms_pending_transactions (id, provider_id, sender, direction, transaction_type, amount_minor, transaction_date, dedup_key, created_at, updated_at) VALUES ('p1', 'cbe', 'CBE', 'debit', 'expense', 5000, 1700000000, 'k1', 1700000000, 1700000000);
          ''');
        },
      ),
    );
    final incomes = await migratedDb.getAllIncome();
    final pending = await migratedDb.getPendingSmsTransactions();
    expect(incomes.length, 1);
    expect(incomes.first.amount, 1500000);
    expect(pending.length, 1);
    expect(pending.first.id, 'p1');
    await migratedDb.close();
  });

  test('quiet hours suppresses OS notification popup while recording history',
      () async {
    await db.upsertSettings(SettingsCompanion.insert(
      quietHoursStart: const Value(22),
      quietHoursEnd: const Value(7),
    ));
    final presenter = _FakePresenter();
    final engine = LocalNotificationEngine(db, presenter);
    await db.insertIncome(IncomeCompanion.insert(
      title: 'Salary',
      amount: 100000,
      category: 'salary',
      date: DateTime(2026, 12, 1),
      incomeType: 'salary',
    ));
    await db.insertExpense(ExpensesCompanion.insert(
      title: 'Rent',
      amount: 95000,
      categoryId: 1,
      date: DateTime(2026, 12, 2),
      paymentMethod: 'bankTransfer',
    ));

    final ctx = await FinancialContextAssembler.fromDatabase(db,
        now: DateTime(2026, 12, 3, 23, 30)); // 23:30 is inside 22..7 quiet hours
    await engine.evaluate(
      analysis: const LocalFinancialEngine().analyze(ctx),
      context: ctx,
    );
    // Recorded in DB history, but non-critical/threshold popups suppressed during quiet hours
    final stored = await db.getAllNotifications();
    expect(stored, isNotEmpty);
    // Threshold alert should not have popped up during quiet hours
    expect(
      presenter.shownTitles.where((t) => t.contains('budget')),
      isEmpty,
    );
  });
}
