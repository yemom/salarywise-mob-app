import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/ai/models.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/notifications/local_notification_engine.dart';
import 'package:salarywise_ai/core/services/notification_service.dart';

class FakeNotificationPresenter implements NotificationPresenter {
  final List<(String title, String body)> shown = [];

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String channelId = 'default',
  }) async {
    shown.add((title, body));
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
    final now = DateTime.now();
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
            date: now.subtract(const Duration(days: 2))),
        ExpenseEntry(
            category: 'Rent',
            title: 'Rent',
            amountMinor: 1,
            date: now.subtract(const Duration(days: 3))),
      ],
      incomes: [
        IncomeEntry(
            category: 'salary',
            incomeType: 'salary',
            amountMinor: incomeMinor,
            date: now.subtract(const Duration(days: 5))),
      ],
      savings: savings,
      budgets: const [],
      now: now,
    );
  }

  test('warning threshold generates exactly one alert', () async {
    final ctx = context(); // 80% used
    final analysis = engine.analyze(ctx);
    final alerts = await notificationEngine.evaluate(
        analysis: analysis, context: ctx, warningThreshold: 70);

    expect(alerts, hasLength(1));
    expect(alerts.first.type, 'SPENDING_THRESHOLD');
    expect(presenter.shown, hasLength(1));
    expect(await db.getAllNotifications(), hasLength(1));
  });

  test('duplicate evaluation is suppressed by cooldown', () async {
    final ctx = context();
    final analysis = engine.analyze(ctx);
    await notificationEngine.evaluate(analysis: analysis, context: ctx);
    await notificationEngine.evaluate(analysis: analysis, context: ctx);

    expect(presenter.shown, hasLength(1));
    expect(await db.getAllNotifications(), hasLength(1));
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
    final now = DateTime.now();
    final ctx = context(
      savings: [SavingEntry(amountMinor: 200000, date: now.subtract(const Duration(days: 1)))],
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
}
