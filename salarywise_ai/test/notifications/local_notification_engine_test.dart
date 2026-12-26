import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/ai/models.dart';
import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/notifications/local_notification_engine.dart';
import 'package:salarywise_ai/core/services/notification_service.dart';

class FakeNotificationPresenter implements NotificationPresenter {
  final List<(String title, String body, String channelId)> shown = [];

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String channelId = 'default',
  }) async {
    shown.add((title, body, channelId));
  }
}

void main() {
  const engine = LocalFinancialEngine();
  late SalaryWiseDatabase db;
  late FakeNotificationPresenter presenter;
  late LocalNotificationEngine notificationEngine;

  setUp(() {
    db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
    presenter = FakeNotificationPresenter();
    notificationEngine = LocalNotificationEngine(db, presenter);
  });

  tearDown(() async {
    await db.close();
  });

  FinancialContext context({
    int salaryMinor = 1000000,
    int incomeMinor = 1000000,
    int expenseMinor = 800000,
    List<SavingEntry> savings = const [],
    int savingsTarget = 0,
  }) {
    // Fixed date inside the salary cycle (payday 25 => cycle 25th..24th).
    final now = DateTime(2026, 6, 28);
    return FinancialContext(
      currencyCode: 'ETB',
      salaryMinor: salaryMinor,
      salaryPaymentDay: 25,
      monthlySavingsTargetMinor: savingsTarget,
      expenses: [
        ExpenseEntry(
            category: 'Food and groceries',
            title: 'Food',
            amountMinor: expenseMinor,
            date: DateTime(2026, 6, 26)),
        ExpenseEntry(
            category: 'Rent',
            title: 'Rent',
            amountMinor: 1,
            date: DateTime(2026, 6, 25)),
      ],
      incomes: [
        IncomeEntry(
            category: 'salary',
            incomeType: 'salary',
            amountMinor: incomeMinor,
            date: DateTime(2026, 6, 25)),
      ],
      savings: savings,
      budgets: const [],
      now: now,
    );
  }

  test('warning threshold generates a spending-threshold alert', () async {
    final ctx = context(); // 80% used
    final analysis = engine.analyze(ctx);
    final alerts = await notificationEngine.evaluate(
        analysis: analysis, context: ctx, warningThreshold: 70);

    final thresholdAlerts =
        alerts.where((a) => a.type == 'SPENDING_THRESHOLD').toList();
    expect(thresholdAlerts, hasLength(1));
    expect(thresholdAlerts.first.priority, 'WARNING');
    // At least the threshold alert was persisted and shown.
    expect(presenter.shown.isNotEmpty, isTrue);
    final stored = await db.getAllNotifications();
    expect(stored.any((n) => n.notificationType == 'SPENDING_THRESHOLD'), isTrue);
  });

  test('duplicate evaluation is suppressed by cooldown', () async {
    final ctx = context();
    final analysis = engine.analyze(ctx);
    final first = await notificationEngine.evaluate(analysis: analysis, context: ctx);
    final second = await notificationEngine.evaluate(analysis: analysis, context: ctx);

    // Same context evaluated twice should not emit duplicate alerts/notifications.
    expect(first.isNotEmpty, isTrue);
    expect(second, isEmpty);
    final stored = await db.getAllNotifications();
    expect(stored.length, first.length);
    expect(presenter.shown.length, first.length);
  });

  test('critical spending produces a critical alert', () async {
    final ctx = context(expenseMinor: 970000);
    final analysis = engine.analyze(ctx);
    final alerts = await notificationEngine.evaluate(
        analysis: analysis, context: ctx, criticalThreshold: 95);

    expect(alerts, isNotEmpty);
    expect(alerts.first.priority, 'CRITICAL');
  });

  test('no alerts without any financial activity', () async {
    final ctx = FinancialContext(
      currencyCode: 'ETB',
      salaryMinor: 0,
      salaryPaymentDay: 1,
      monthlySavingsTargetMinor: 0,
      expenses: const [],
      incomes: const [],
      savings: const [],
      budgets: const [],
      now: DateTime.now(),
    );
    final alerts = await notificationEngine.evaluate(
        analysis: engine.analyze(ctx), context: ctx);
    expect(alerts, isEmpty);
  });

  test('savings target reached produces a success alert', () async {
    final ctx = context(
      savings: [SavingEntry(amountMinor: 200000, date: DateTime(2026, 6, 26))],
      savingsTarget: 200000,
    );
    final alerts = await notificationEngine.evaluate(
        analysis: engine.analyze(ctx), context: ctx);
    final savingsAlert = alerts.where((a) => a.type == 'SAVINGS_PROGRESS');
    expect(savingsAlert, isNotEmpty);
    expect(savingsAlert.first.priority, 'SUCCESS');
  });

  test('notifications can be disabled entirely', () async {
    final ctx = context();
    final alerts = await notificationEngine.evaluate(
        analysis: engine.analyze(ctx), context: ctx, notificationsEnabled: false);
    expect(alerts, isEmpty);
    expect(presenter.shown, isEmpty);
  });

  test('analysis-complete notification is deduplicated', () async {
    final first = await notificationEngine.notifyAnalysisComplete('Summary text');
    final second = await notificationEngine.notifyAnalysisComplete('Summary text');
    expect(first, isTrue);
    expect(second, isFalse);
  });

  group('Critical 10% Remaining Income Alert (Scenarios A-F)', () {
    FinancialContext buildCycleContext({
      required int incomeMinor,
      required int expenseMinor,
      int savingsMinor = 0,
      String incomeStatus = 'received',
    }) {
      final now = DateTime.now();
      return FinancialContext(
        userId: 1,
        currencyCode: 'ETB',
        salaryMinor: incomeMinor,
        salaryPaymentDay: 1,
        monthlySavingsTargetMinor: 0,
        incomes: [
          IncomeEntry(
            category: 'salary',
            incomeType: 'salary',
            status: incomeStatus,
            amountMinor: incomeMinor,
            date: DateTime(now.year, now.month, 1),
          ),
        ],
        expenses: [
          if (expenseMinor > 0)
            ExpenseEntry(
              category: 'Bills',
              title: 'Cycle expense',
              amountMinor: expenseMinor,
              date: now,
            ),
        ],
        savings: [
          if (savingsMinor > 0)
            SavingEntry(amountMinor: savingsMinor, date: now),
        ],
        budgets: const [],
        now: now,
      );
    }

    test('Scenario A: triggers at 8.33% remaining on critical channel', () async {
      final ctx = buildCycleContext(
        incomeMinor: 3000000,
        expenseMinor: 2650000,
        savingsMinor: 100000,
      );
      final analysis = engine.analyze(ctx);
      expect(analysis.snapshot.isCritical10Percent, isTrue);
      final alerts = await notificationEngine.evaluate(
        analysis: analysis,
        context: ctx,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      final critical = alerts.where(
          (a) => a.type.startsWith('LOW_BALANCE_10_PERCENT_'));
      expect(critical, hasLength(1));
      expect(critical.first.priority, 'CRITICAL');
      expect(
        presenter.shown.any((s) => s.$3 == AppConstants.channelCriticalAlerts),
        isTrue,
      );
    });

    test('Scenario B: boundary exactly 10.00% triggers alert', () async {
      final ctx = buildCycleContext(incomeMinor: 3000000, expenseMinor: 2700000);
      final analysis = engine.analyze(ctx);
      expect(analysis.snapshot.isCritical10Percent, isTrue);
      final alerts = await notificationEngine.evaluate(
        analysis: analysis,
        context: ctx,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      expect(
        alerts.where((a) => a.type.startsWith('LOW_BALANCE_10_PERCENT_')),
        hasLength(1),
      );
    });

    test('Scenario C: above 10% does not trigger alert', () async {
      final ctx = buildCycleContext(incomeMinor: 3000000, expenseMinor: 2500000);
      final analysis = engine.analyze(ctx);
      expect(analysis.snapshot.isCritical10Percent, isFalse);
      final alerts = await notificationEngine.evaluate(
        analysis: analysis,
        context: ctx,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      expect(
        alerts.where((a) => a.type.startsWith('LOW_BALANCE_10_PERCENT_')),
        isEmpty,
      );
    });

    test('Scenario D: deduplicated on subsequent expense while <= 10%', () async {
      final ctx1 = buildCycleContext(incomeMinor: 3000000, expenseMinor: 2750000);
      await notificationEngine.evaluate(
        analysis: engine.analyze(ctx1),
        context: ctx1,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      final ctx2 = buildCycleContext(incomeMinor: 3000000, expenseMinor: 2800000);
      final second = await notificationEngine.evaluate(
        analysis: engine.analyze(ctx2),
        context: ctx2,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      expect(
        second.where((a) => a.type.startsWith('LOW_BALANCE_10_PERCENT_')),
        isEmpty,
      );
    });

    test('Scenario E: recovery above 10% resets and re-triggers on next drop', () async {
      final ctxLow = buildCycleContext(incomeMinor: 3000000, expenseMinor: 2750000);
      await notificationEngine.evaluate(
        analysis: engine.analyze(ctxLow),
        context: ctxLow,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      // Recover above 10% with additional income
      final ctxRecovered = buildCycleContext(incomeMinor: 4000000, expenseMinor: 2750000);
      await notificationEngine.evaluate(
        analysis: engine.analyze(ctxRecovered),
        context: ctxRecovered,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      // Drop <= 10% again
      final ctxLowAgain = buildCycleContext(incomeMinor: 4000000, expenseMinor: 3700000);
      final retriggered = await notificationEngine.evaluate(
        analysis: engine.analyze(ctxLowAgain),
        context: ctxLowAgain,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      expect(
        retriggered.where((a) => a.type.startsWith('LOW_BALANCE_10_PERCENT_')),
        hasLength(1),
      );
    });

    test('Scenario F: expected-only income does not trigger 10% alert', () async {
      final ctx = buildCycleContext(
        incomeMinor: 3000000,
        expenseMinor: 500000,
        incomeStatus: 'expected',
      );
      final analysis = engine.analyze(ctx);
      expect(analysis.snapshot.totalIncomeMinor, 0);
      expect(analysis.snapshot.isCritical10Percent, isFalse);
      final alerts = await notificationEngine.evaluate(
        analysis: analysis,
        context: ctx,
        warningThreshold: 99,
        criticalThreshold: 99,
      );
      expect(
        alerts.where((a) => a.type.startsWith('LOW_BALANCE_10_PERCENT_')),
        isEmpty,
      );
    });
  });
}
