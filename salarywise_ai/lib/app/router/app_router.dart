
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/pin_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/session_controller.dart';
import '../../features/ai_assistant/screens/ai_chat_screen.dart';
import '../../features/ai_assistant/screens/recommendation_center_screen.dart';
import '../../features/analytics/screens/analytics_screen.dart';
import '../../features/budgets/screens/budgets_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/expenses/screens/add_expense_screen.dart';
import '../../features/expenses/screens/expense_list_screen.dart';
import '../../features/forecasting/screens/forecast_screen.dart';
import '../../features/health/screens/financial_health_screen.dart';
import '../../features/income/screens/add_income_screen.dart';
import '../../features/income/screens/income_list_screen.dart';
import '../../features/notifications/screens/notification_center_screen.dart';
import '../../features/onboarding/screens/financial_setup_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/reports/screens/reports_screen.dart';
import '../../features/savings/screens/savings_goals_screen.dart';
import '../../features/savings/screens/savings_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/sms_integration/screens/sms_integration_screen.dart';
import '../../features/sms_integration/screens/sms_manual_import_screen.dart';
import '../../features/sms_integration/screens/sms_onboarding_screen.dart';
import '../../features/sms_integration/screens/sms_review_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/transactions/screens/transaction_history_screen.dart';
import '../../core/database/salarywise_database.dart';
import '../../core/services/notification_service.dart';

/// Route names used throughout the application.
abstract class AppRoute {
  AppRoute._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String setup = '/setup';
  static const String pin = '/pin';
  static const String login = '/login';
  static const String register = '/register';

  // Main shell destinations
  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String aiAssistant = '/ai-assistant';
  static const String savings = '/savings';
  static const String profile = '/profile';

  // Feature routes
  static const String incomeList = '/income';
  static const String expenseList = '/expenses';
  static const String addIncome = '/income/add';
  static const String editIncome = '/income/edit';
  static const String addExpense = '/expenses/add';
  static const String editExpense = '/expenses/edit';
  static const String transactionHistory = '/transaction-history';
  static const String analytics = '/analytics';
  static const String forecast = '/forecast';
  static const String financialHealth = '/financial-health';
  static const String budgets = '/budgets';
  static const String addBudget = '/budgets/add';
  static const String savingsGoals = '/savings-goals';
  static const String addSavingsGoal = '/savings-goals/add';
  static const String recommendations = '/recommendations';
  static const String reports = '/reports';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String smsIntegration = '/sms-integration';
  static const String smsOnboarding = '/sms-onboarding';
  static const String smsReview = '/sms-review';
  static const String smsManualImport = '/sms-manual-import';
}

/// Bridging listenable so GoRouter refreshes when the session changes.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(sessionProvider, (previous, next) {
      if (previous?.initialized != next.initialized ||
          previous?.onboarded != next.onboarded ||
          previous?.unlocked != next.unlocked) {
        notifyListeners();
      }
    });
  }
}

/// Provides the application GoRouter.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoute.splash,
    debugLogDiagnostics: false,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final location = state.matchedLocation;

      if (!session.initialized) {
        return location == AppRoute.splash ? null : AppRoute.splash;
      }

      final onboardingPages = [AppRoute.onboarding, AppRoute.setup];
      if (!session.onboarded) {
        return onboardingPages.contains(location) ? null : AppRoute.onboarding;
      }

      if (!session.unlocked) {
        return location == AppRoute.pin ? null : AppRoute.pin;
      }

      final publicAfterUnlock = [
        AppRoute.splash,
        AppRoute.pin,
        AppRoute.onboarding,
        AppRoute.setup,
      ];
      if (publicAfterUnlock.contains(location)) {
        return AppRoute.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoute.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(
          path: AppRoute.onboarding,
          builder: (context, state) => const OnboardingScreen()),
      GoRoute(
          path: AppRoute.setup,
          builder: (context, state) => const FinancialSetupScreen()),
      GoRoute(path: AppRoute.pin, builder: (context, state) => const PinScreen()),
      GoRoute(path: AppRoute.login, builder: (context, state) => const LoginScreen()),
      GoRoute(
          path: AppRoute.register,
          builder: (context, state) => const RegisterScreen()),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
              path: AppRoute.home,
              builder: (context, state) => const DashboardScreen()),
          GoRoute(
              path: AppRoute.transactions,
              builder: (context, state) => const TransactionHistoryScreen()),
          GoRoute(
              path: AppRoute.aiAssistant,
              builder: (context, state) => const AiChatScreen()),
          GoRoute(
              path: AppRoute.savings,
              builder: (context, state) => const SavingsScreen()),
          GoRoute(
              path: AppRoute.profile,
              builder: (context, state) => const ProfileScreen()),
        ],
      ),
      GoRoute(
          path: AppRoute.incomeList,
          builder: (context, state) => const IncomeListScreen()),
      GoRoute(
          path: AppRoute.expenseList,
          builder: (context, state) => const ExpenseListScreen()),
      GoRoute(
        path: AppRoute.addIncome,
        builder: (context, state) => const AddIncomeScreen(),
      ),
      GoRoute(
        path: AppRoute.editIncome,
        builder: (context, state) {
          final existing = state.extra;
          return AddIncomeScreen(
              existing: existing is IncomeData ? existing : null);
        },
      ),
      GoRoute(
        path: AppRoute.addExpense,
        builder: (context, state) => const AddExpenseScreen(),
      ),
      GoRoute(
        path: AppRoute.editExpense,
        builder: (context, state) {
          final existing = state.extra;
          return AddExpenseScreen(existing: existing is Expense ? existing : null);
        },
      ),
      GoRoute(
          path: AppRoute.transactionHistory,
          builder: (context, state) => const TransactionHistoryScreen()),
      GoRoute(
          path: AppRoute.analytics,
          builder: (context, state) => const AnalyticsScreen()),
      GoRoute(
          path: AppRoute.forecast,
          builder: (context, state) => const ForecastScreen()),
      GoRoute(
          path: AppRoute.financialHealth,
          builder: (context, state) => const FinancialHealthScreen()),
      GoRoute(
          path: AppRoute.budgets,
          builder: (context, state) => const BudgetsScreen()),
      GoRoute(
          path: AppRoute.savingsGoals,
          builder: (context, state) => const SavingsGoalsScreen()),
      GoRoute(
          path: AppRoute.recommendations,
          builder: (context, state) => const RecommendationCenterScreen()),
      GoRoute(
          path: AppRoute.reports,
          builder: (context, state) => const ReportsScreen()),
      GoRoute(
          path: AppRoute.notifications,
          builder: (context, state) => const NotificationCenterScreen()),
      GoRoute(
          path: AppRoute.settings,
          builder: (context, state) => const SettingsScreen()),
      GoRoute(
          path: AppRoute.smsIntegration,
          builder: (context, state) => const SmsIntegrationScreen()),
      GoRoute(
          path: AppRoute.smsOnboarding,
          builder: (context, state) => const SmsOnboardingScreen()),
      GoRoute(
          path: AppRoute.smsReview,
          builder: (context, state) => const SmsReviewScreen()),
      GoRoute(
          path: AppRoute.smsManualImport,
          builder: (context, state) => const SmsManualImportScreen()),
    ],
  );

  NotificationService.onNotificationTapped = (_) {
    final session = ref.read(sessionProvider);
    if (session.initialized && session.onboarded && session.unlocked) {
      router.push(AppRoute.notifications);
    }
  };

  return router;
});
