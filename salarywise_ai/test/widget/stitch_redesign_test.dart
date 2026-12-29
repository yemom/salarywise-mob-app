import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/app/theme/app_theme.dart';
import 'package:salarywise_ai/app/widgets/common_widgets.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/ai/models.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/core/providers/financial_providers.dart';
import 'package:salarywise_ai/features/ai_assistant/screens/ai_chat_screen.dart';
import 'package:salarywise_ai/features/dashboard/screens/dashboard_screen.dart';
import 'package:salarywise_ai/features/forecasting/screens/forecast_screen.dart';
import 'package:salarywise_ai/features/health/screens/financial_health_screen.dart';
import 'package:salarywise_ai/features/income/providers/income_providers.dart';
import 'package:salarywise_ai/features/onboarding/screens/onboarding_screen.dart';
import 'package:salarywise_ai/features/savings/providers/savings_providers.dart';
import 'package:salarywise_ai/features/sms_integration/sms_integration_service.dart';
import 'package:salarywise_ai/features/transactions/providers/transaction_providers.dart';

FinancialAnalysisResult _sampleAnalysis({bool critical = false}) {
  final income = 3000000;
  final expenses = critical ? 2750000 : 1250000;
  final savings = 100000;
  final available = income - expenses - savings;
  return FinancialAnalysisResult(
    snapshot: FinancialSnapshot(
      totalIncomeMinor: income,
      totalExpensesMinor: expenses,
      totalSavingsMinor: savings,
      availableBalanceMinor: available,
      budgetUtilizationPercent: expenses / income * 100,
      averageDailySpendingMinor: 50000,
      currencyCode: 'ETB',
    ),
    forecast: SalaryForecast(
      averageDailySpendingMinor: 50000,
      averageWeeklySpendingMinor: 350000,
      predictedRemainingExpensesMinor: 600000,
      projectedEndBalanceMinor: available - 600000,
      remainingDaysUntilSalary: 12,
      confidence: 0.75,
      hasEnoughData: true,
      predictedDepletionDate: critical ? DateTime.now().add(const Duration(days: 3)) : null,
    ),
    anomalies: const [],
    recommendations: const [
      FinancialRecommendation(
        type: '50_30_20',
        title: '50/30/20 budget plan',
        message: 'Aim for 20% savings.',
        amountMinor: 600000,
        priority: 'INFO',
      ),
    ],
    riskLevel: critical ? RiskLevel.critical : RiskLevel.low,
    summary: 'Your spending is tracked across the active salary cycle.',
  );
}

void main() {
  testWidgets('Stitch reusable widgets render in light and dark themes',
      (tester) async {
    for (final theme in [lightTheme(), darkTheme()]) {
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(
            children: [
              const StitchHeroCard(child: Text('Hero Balance')),
              StitchQuickAction(
                icon: Icons.add,
                label: 'Log expense',
                tintColor: AppColors.lightCritical,
                onTap: () {},
              ),
              StitchAiInsightCard(
                title: 'AI Financial Summary',
                body: 'All good.',
                actionLabel: 'View forecast',
                onAction: () {},
              ),
            ],
          ),
        ),
      ));
      expect(find.text('Hero Balance'), findsOneWidget);
      expect(find.text('Log expense'), findsOneWidget);
      expect(find.text('AI Financial Summary'), findsOneWidget);
    }
  });

  testWidgets('DashboardScreen displays Stitch hero, tabs, and critical alert',
      (tester) async {
    final criticalAnalysis = _sampleAnalysis(critical: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currencyCodeProvider.overrideWithValue('ETB'),
          financialAnalysisProvider
              .overrideWithValue(AsyncValue.data(criticalAnalysis)),
          transactionListProvider.overrideWithValue([
            TransactionItem(
              id: 1,
              title: 'Shoa Supermarket',
              category: 'Food and groceries',
              amountMinor: 85000,
              date: DateTime.now(),
              isExpense: true,
            ),
          ]),
          notificationsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          pendingSyncCountProvider.overrideWith((ref) => Stream.value(0)),
          savingsRecommendationsProvider.overrideWithValue(const []),
          smsIntegrationNotifierProvider
              .overrideWith((ref) => SmsIntegrationNotifier(ref)),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SalaryWise AI'), findsOneWidget);
    expect(find.text('Available balance'), findsOneWidget);
    expect(find.textContaining('Critical: Remaining balance'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Shoa Supermarket'), 250);
    expect(find.text('Shoa Supermarket'), findsOneWidget);

    // Switch Spending & Forecast tabs: Categories & Forecast
    await tester.ensureVisible(find.text('Categories'));
    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Food and groceries'), findsOneWidget);

    await tester.ensureVisible(find.text('Forecast'));
    await tester.tap(find.text('Forecast'));
    await tester.pumpAndSettle();
    expect(find.text('Daily avg spending'), findsOneWidget);
  });

  testWidgets('AiChatScreen shows offline status and prompt suggestions',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          financialAnalysisProvider
              .overrideWithValue(AsyncValue.data(_sampleAnalysis())),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          home: const AiChatScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('AI Assistant'), findsOneWidget);
    expect(find.text('Ask about your money'), findsOneWidget);
    expect(find.text('How much money do I have?'), findsOneWidget);
  });

  testWidgets('ForecastScreen renders projected balance and confidence',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currencyCodeProvider.overrideWithValue('ETB'),
          financialAnalysisProvider
              .overrideWithValue(AsyncValue.data(_sampleAnalysis())),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          home: const ForecastScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Salary forecast'), findsOneWidget);
    expect(find.text('Projected end-of-cycle'), findsOneWidget);
    expect(find.text('75% conf'), findsOneWidget);
  });

  testWidgets('OnboardingScreen renders 3 slides cleanly', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: lightTheme(),
      home: const OnboardingScreen(),
    ));
    expect(find.text('Take control of your salary'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('AI that understands your money'), findsOneWidget);
  });

  testWidgets('FinancialHealthScreen renders risk score and breakdown',
      (tester) async {
    final analysis = _sampleAnalysis(critical: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currencyCodeProvider.overrideWithValue('ETB'),
          financialAnalysisProvider.overrideWithValue(AsyncValue.data(analysis)),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          home: const FinancialHealthScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Financial Health'), findsOneWidget);
    expect(find.text('Financial Risk Score'), findsOneWidget);
    expect(find.text('Savings rate'), findsOneWidget);
  });

  test('LocalFinancialEngine computes deterministic risk score and affordability',
      () {
    const engine = LocalFinancialEngine();
    final now = DateTime.now();
    final ctx = FinancialContext(
      userId: 1,
      currencyCode: 'ETB',
      salaryMinor: 2500000,
      salaryPaymentDay: 1,
      monthlySavingsTargetMinor: 500000,
      incomes: [
        IncomeEntry(
          category: 'salary',
          incomeType: 'salary',
          status: 'received',
          amountMinor: 2500000,
          date: DateTime(now.year, now.month, 1),
        ),
      ],
      expenses: [
        ExpenseEntry(
          category: 'Rent',
          title: 'Rent',
          amountMinor: 1000000,
          date: now,
        ),
        ExpenseEntry(
          category: 'Entertainment',
          title: 'Movies',
          amountMinor: 1300000,
          date: now,
        ),
      ],
      savings: const [],
      budgets: const [],
      now: now,
    );
    final result = engine.analyze(ctx);
    expect(result.riskScore, greaterThan(0));
    expect(result.risks, isNotEmpty);
    expect(result.essentialExpensesMinor, 1000000);
    expect(result.discretionaryExpensesMinor, 1300000);

    final affordReply = engine.answerQuestion(
      'Can I afford ETB 5000?',
      ctx,
      result,
    );
    expect(affordReply, contains('Not recommended'));
  });
}
