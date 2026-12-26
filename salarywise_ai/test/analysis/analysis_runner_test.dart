import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/analysis/analysis_runner_core.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/notifications/local_notification_engine.dart';

import '../notifications/local_notification_engine_test.dart' show FakeNotificationPresenter;

void main() {
  const engine = LocalFinancialEngine();
  late SalaryWiseDatabase db;
  late FakeNotificationPresenter presenter;
  late LocalNotificationEngine notificationEngine;
  // Fixed "now" keeps the test deterministic (payday 25 => cycle 25th..24th).
  final now = DateTime(2026, 6, 28);

  setUp(() async {
    db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
    presenter = FakeNotificationPresenter();
    notificationEngine = LocalNotificationEngine(db, presenter);
    await db.insertUser(UsersCompanion.insert(
      name: 'Test User',
      salaryAmount: const Value(2500000),
      salaryPaymentDate: const Value(25),
    ));
    await db.insertIncome(IncomeCompanion.insert(
      title: 'Salary',
      amount: 2500000,
      category: 'salary',
      date: DateTime(2026, 6, 26), // inside the 25th->24th cycle
      incomeType: 'salary',
    ));
  });

  tearDown(() async {
    await db.close();
  });

  Future<String?> run({bool force = false, int intervalDays = 10}) =>
      AnalysisRunnerCore.runIfDue(
        db: db,
        engine: engine,
        notificationEngine: notificationEngine,
        force: force,
        intervalDays: intervalDays,
        now: now,
      );

  test('first run analyzes and stores the report', () async {
    final summary = await run();
    expect(summary, isNotNull);
    final stored = await db.getLatestFinancialAnalysis();
    expect(stored, isNotNull);
    expect(stored!.totalIncome, 2500000);
  });

  test('second run within 10 days is skipped', () async {
    await run();
    final second = await run();
    expect(second, isNull);
    expect((await db.getAllFinancialAnalysis()), hasLength(1));
  });

  test('forced run ignores the 10-day window', () async {
    await run();
    final forced = await run(force: true);
    expect(forced, isNotNull);
    expect((await db.getAllFinancialAnalysis()), hasLength(2));
  });

  test('custom interval is honored', () async {
    await db.insertFinancialAnalysis(FinancialAnalysisCompanion.insert(
      analysisDate: Value(now.subtract(const Duration(days: 4))),
      periodStart: now.subtract(const Duration(days: 7)),
      periodEnd: now,
      totalIncome: 0,
      totalExpenses: 0,
      availableBalance: 0,
      averageDailySpending: 0,
      predictedExpenses: 0,
      predictedEndBalance: 0,
      financialRiskLevel: 'low',
    ));
    // 10-day interval: not due yet
    expect(await run(), isNull);
    // 3-day interval: due
    expect(
      await run(intervalDays: 3),
      isNotNull,
    );
  });
}
