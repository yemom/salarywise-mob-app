
/// Application-wide constants.
class AppConstants {
  AppConstants._();

  /// Application name.
  static const String appName = 'SalaryWise AI';

  /// Package / application ID.
  static const String appPackage = 'com.salarywise.salarywise_ai';

  /// Default background analysis interval in days (10 days).
  static const int backgroundAnalysisIntervalDays = 10;

  /// Alert consumption thresholds (percentage of available budget consumed).
  static const int alertLevel1WarningThreshold = 70;
  static const int alertLevel2HighSpendingThreshold = 85;
  static const int alertLevel3CriticalThreshold = 95;

  /// Default PIN length.
  static const int pinLength = 4;

  /// Database name.
  static const String databaseName = 'salarywise.db';

  /// Workmanager task names.
  static const String backgroundAnalysisTask = 'backgroundFinancialAnalysis';
  static const String immediateRecalcTask = 'immediateFinancialRecalculation';

  /// Notification channel IDs.
  static const String channelGeneral = 'salarywise_general';
  static const String channelAlerts = 'salarywise_alerts';
  static const String channelCriticalAlerts = 'salarywise_critical_alerts';
  static const String channelAnalysis = 'salarywise_analysis';

  /// Notification IDs.
  static const int notificationDailySummary = 1001;
  static const int notificationAnalysisComplete = 1002;
  static const int notificationSalaryDepletion = 1003;
  static const int notificationCriticalLowBalance = 1004;
}

enum SalaryFrequency {
  monthly,
  weekly,
  biweekly,
  custom;

  String get label {
    switch (this) {
      case SalaryFrequency.monthly:
        return 'Monthly';
      case SalaryFrequency.weekly:
        return 'Weekly';
      case SalaryFrequency.biweekly:
        return 'Biweekly';
      case SalaryFrequency.custom:
        return 'Custom';
    }
  }

  int get daysPerPeriod {
    switch (this) {
      case SalaryFrequency.monthly:
        return 30;
      case SalaryFrequency.weekly:
        return 7;
      case SalaryFrequency.biweekly:
        return 14;
      case SalaryFrequency.custom:
        return 30;
    }
  }
}

enum IncomeType {
  salary,
  freelance,
  business,
  bonus,
  rental,
  other;

  String get label {
    switch (this) {
      case IncomeType.salary:
        return 'Salary';
      case IncomeType.freelance:
        return 'Freelance';
      case IncomeType.business:
        return 'Business';
      case IncomeType.bonus:
        return 'Bonus';
      case IncomeType.rental:
        return 'Rental';
      case IncomeType.other:
        return 'Other';
    }
  }
}

enum IncomeStatus {
  expected,
  received;

  String get label {
    switch (this) {
      case IncomeStatus.expected:
        return 'Expected';
      case IncomeStatus.received:
        return 'Received';
    }
  }
}

enum PaymentMethod {
  cash,
  mobileMoney,
  bankTransfer,
  card,
  other;

  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.mobileMoney:
        return 'Mobile Money';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.other:
        return 'Other';
    }
  }
}

enum ExpenseType {
  fixed,
  variable;

  String get label {
    switch (this) {
      case ExpenseType.fixed:
        return 'Fixed';
      case ExpenseType.variable:
        return 'Variable';
    }
  }
}

enum FinancialHealthStatus {
  excellent,
  good,
  moderate,
  warning,
  critical;

  String get label {
    switch (this) {
      case FinancialHealthStatus.excellent:
        return 'Excellent';
      case FinancialHealthStatus.good:
        return 'Good';
      case FinancialHealthStatus.moderate:
        return 'Moderate';
      case FinancialHealthStatus.warning:
        return 'Warning';
      case FinancialHealthStatus.critical:
        return 'Critical';
    }
  }
}

enum SavingsType {
  manual,
  goal,
  automatic,
  emergency;

  String get label {
    switch (this) {
      case SavingsType.manual:
        return 'Manual';
      case SavingsType.goal:
        return 'Goal';
      case SavingsType.automatic:
        return 'Automatic';
      case SavingsType.emergency:
        return 'Emergency';
    }
  }
}

enum NotificationType {
  spendingWarning,
  highSpending,
  critical,
  salaryDepletionPrediction,
  savingsReminder,
  dailySummary,
  analysisComplete,
  general;

  String get label {
    switch (this) {
      case NotificationType.spendingWarning:
        return 'Spending Warning';
      case NotificationType.highSpending:
        return 'High Spending';
      case NotificationType.critical:
        return 'Critical';
      case NotificationType.salaryDepletionPrediction:
        return 'Salary Depletion Prediction';
      case NotificationType.savingsReminder:
        return 'Savings Reminder';
      case NotificationType.dailySummary:
        return 'Daily Summary';
      case NotificationType.analysisComplete:
        return 'Analysis Complete';
      case NotificationType.general:
        return 'General';
    }
  }
}

enum ThemeModeSetting {
  light,
  dark,
  system;

  String get label {
    switch (this) {
      case ThemeModeSetting.light:
        return 'Light';
      case ThemeModeSetting.dark:
        return 'Dark';
      case ThemeModeSetting.system:
        return 'System';
    }
  }
}

