import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/ai/models.dart';
import 'package:salarywise_ai/core/analysis/analysis_runner_core.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/notifications/local_notification_engine.dart';
import 'package:salarywise_ai/core/services/notification_service.dart';
import 'package:salarywise_ai/features/savings/domain/savings_recommendation_engine.dart';

class _CapturingPresenter implements NotificationPresenter {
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
  group('SavingsRecommendationEngine', () {
    final now = DateTime(2026, 6, 20);
    final categories = [
      ExpenseCategory(
        id: 1,
        name: 'Food and groceries',
        categoryType: 'variable',
        color: '#F59E0B',
        icon: 'shopping_basket',
        isDefault: true,
      ),
      ExpenseCategory(
        id: 2,
        name: 'Transportation',
        categoryType: 'variable',
        color: '#3B82F6',
        icon: 'directions_bus',
        isDefault: true,
      ),
      ExpenseCategory(
        id: 3,
        name: 'Banking fees',
        categoryType: 'variable',
        color: '#64748B',
        icon: 'account_balance',
        isDefault: true,
      ),
    ];

    IncomeData makeIncome(int amountMinor) => IncomeData(
          id: 1,
          title: 'Salary',
          amount: amountMinor,
          category: 'salary',
          date: DateTime(2026, 6, 1),
          incomeType: 'salary',
          status: 'received',
          createdAt: now,
        );

    Expense makeExpense({
      required int id,
      required int catId,
      required int amount,
      required DateTime date,
      bool recurring = false,
    }) =>
        Expense(
          id: id,
          title: 'Item $id',
          amount: amount,
          categoryId: catId,
          date: date,
          paymentMethod: 'telebirr',
          isRecurring: recurring,
          createdAt: now,
        );

    test('returns empty when no income is recorded', () {
      final recs = SavingsRecommendationEngine.recommend(
        income: const [],
        expenses: [
          makeExpense(id: 1, catId: 1, amount: 50000, date: DateTime(2026, 6, 5))
        ],
        savings: const [],
        categories: categories,
        goals: const [],
        currency: 'ETB',
        now: now,
        monthlySavingsTarget: 100000,
      );
      expect(recs, isEmpty);
    });

    test(
        'detects food increase, recurring payments, high transport, high fees, near budget, and low saving rate',
        () {
      final recs = SavingsRecommendationEngine.recommend(
        income: [makeIncome(1000000)], // 10,000 ETB
        expenses: [
          // Previous month food: 1,000 ETB
          makeExpense(
              id: 1, catId: 1, amount: 100000, date: DateTime(2026, 5, 10)),
          // Current month food: 3,000 ETB (+200%)
          makeExpense(
              id: 2, catId: 1, amount: 300000, date: DateTime(2026, 6, 10)),
          // Current month transport: 3,000 ETB (35%+ of expenses)
          makeExpense(
              id: 3,
              catId: 2,
              amount: 300000,
              date: DateTime(2026, 6, 12),
              recurring: true),
          // Current month banking fees: 2,500 ETB
          makeExpense(
              id: 4, catId: 3, amount: 250000, date: DateTime(2026, 6, 15)),
        ],
        savings: const [],
        categories: categories,
        goals: const [],
        currency: 'ETB',
        now: now,
        monthlySavingsTarget: 200000,
      );

      final strategies = recs.map((r) => r.strategy).toSet();
      expect(strategies, contains('food_increase'));
      expect(strategies, contains('recurring_review'));
      expect(strategies, contains('high_transport'));
      expect(strategies, contains('high_fees'));
      expect(strategies, contains('near_budget'));
      expect(strategies, contains('low_savings_rate'));
      for (final r in recs) {
        expect(r.evidence, isNotEmpty);
        expect(r.actionLabel, isNotEmpty);
        expect(r.confidenceLevel, isNotEmpty);
      }
    });

    test('never recommends saving money on negative cash flow', () {
      final recs = SavingsRecommendationEngine.recommend(
        income: [makeIncome(500000)],
        expenses: [
          makeExpense(
              id: 1, catId: 1, amount: 700000, date: DateTime(2026, 6, 5))
        ],
        savings: const [],
        categories: categories,
        goals: const [],
        currency: 'ETB',
        now: now,
        monthlySavingsTarget: 100000,
      );
      expect(recs.where((r) => r.strategy == 'low_savings_rate'), isEmpty);
      expect(recs.where((r) => r.strategy == 'near_budget'), isNotEmpty);
    });
  });

  group('Lock-screen notification privacy & AnalysisRunnerCore', () {
    late SalaryWiseDatabase db;
    late _CapturingPresenter presenter;

    setUp(() {
      db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
      presenter = _CapturingPresenter();
    });

    tearDown(() async {
      await db.close();
    });

    test('masks exact amounts on lock screen by default', () async {
      final engine = LocalNotificationEngine(db, presenter);
      const localEngine = LocalFinancialEngine();
      final ctx = FinancialContext(
        currencyCode: 'ETB',
        salaryMinor: 1000000,
        salaryPaymentDay: 1,
        monthlySavingsTargetMinor: 0,
        expenses: [
          ExpenseEntry(
            category: 'Food and groceries',
            title: 'Groceries',
            amountMinor: 850000,
            date: DateTime(2026, 6, 10),
          ),
        ],
        incomes: [
          IncomeEntry(
            category: 'salary',
            incomeType: 'salary',
            amountMinor: 1000000,
            date: DateTime(2026, 6, 1),
          ),
        ],
        savings: const [],
        budgets: const [],
        now: DateTime(2026, 6, 15),
      );
      final analysis = localEngine.analyze(ctx);
      await engine.evaluate(analysis: analysis, context: ctx);

      expect(presenter.shown, isNotEmpty);
      expect(presenter.shown.first.$2, contains('••• ETB'));
    });

    test('skips non-forced due analysis when underlying data has not changed',
        () async {
      final t0 = DateTime(2026, 6, 1);
      await db.insertIncome(IncomeCompanion.insert(
        title: 'Salary',
        amount: 1000000,
        category: 'salary',
        date: t0,
        incomeType: 'salary',
        createdAt: Value(t0),
      ));

      final notifEngine = LocalNotificationEngine(db, presenter);
      const engine = LocalFinancialEngine();

      final first = await AnalysisRunnerCore.runIfDue(
        db: db,
        engine: engine,
        notificationEngine: notifEngine,
        now: DateTime(2026, 6, 2),
      );
      expect(first, isNotNull);

      // 11 days later, but no new transactions were added
      final second = await AnalysisRunnerCore.runIfDue(
        db: db,
        engine: engine,
        notificationEngine: notifEngine,
        now: DateTime(2026, 6, 13),
      );
      expect(second, isNull);
    });
  });
}
