# SalaryWise AI

Intelligent personal salary and expense management, built with Flutter. Offline-first: every
calculation, forecast and recommendation runs on-device against a local SQLite database. Cloud AI
and backend sync are optional and disabled by default.

## Highlights

- **Salary & income management** - salary, freelance, business, bonus, rental and other income with
  monthly history, search, filtering and duplicate-salary protection per payment period.
- **Expense management** - 17 default categories, custom categories, recurring bills, payment
  methods, daily/weekly/monthly/annual views and per-period duplicate protection for recurring
  expenses.
- **Local AI financial engine** - spending analysis, expensive-category detection, unusual spending,
  month-over-month comparison, expense prediction, salary depletion prediction and budget advice,
  all computed from real records (never invented transactions).
- **Salary forecasting** - average daily/weekly/monthly spending, predicted remaining expenses,
  projected end-of-period balance, estimated depletion date, expected savings and shortfall, with
  prediction confidence and a "preliminary" flag when history is short.
- **Savings assistant** - 50/30/20, fixed monthly, daily and weekly strategies, expense reduction,
  emergency fund and goal-based recommendations, each with an explanation grounded in your data.
  Never recommends saving money needed for rent, food or debt payments.
- **Smart alerts** - 6 levels from spending warnings (70%) through high spending (85%), critical
  (95%), salary-depletion prediction, savings reminders and daily summary, calculated from the
  actual available budget, with duplicate suppression and a notification history.
- **10-day background analysis** - Workmanager periodic task that re-runs the financial analysis
  every 10 days (OS-permitting), storing results and notifying you.
- **Offline-first** - works with no internet; Drift/SQLite is the single source of truth.
- **Security** - PIN lock (hashed, stored in encrypted secure storage), optional biometric unlock.
- **Reports** - PDF monthly report and CSV exports for expenses and savings.
- **Premium fintech UI** - Material 3, light/dark themes, dashboard cards, interactive charts.
- **Multi-currency** - ETB (suggested), USD, EUR, GBP. No conversion without an exchange rate.

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter (stable) / Dart |
| State management | Riverpod |
| Local database | Drift (SQLite) |
| Architecture | Clean Architecture, feature-based |
| Background | Workmanager + flutter_local_notifications |
| Charts | fl_chart |
| Security | flutter_secure_storage + local_auth |
| Reports | pdf + csv |
| Optional cloud | Firebase Messaging, REST sync (off by default) |

## Project layout

```
lib/
  app/               # App entry, router, theme, shared widgets
  core/              # Cross-cutting: database, AI engine, providers, services,
                     #   notifications, network, sync, security, utils
  features/          # Feature modules (Clean Architecture slices)
    auth/            #   Session, PIN, login/register
    onboarding/      #   First-run wizard + financial setup
    dashboard/       #   Home dashboard
    income/          #   Income list + forms
    expenses/        #   Expense list + forms
    savings/         #   Savings, goals, budgets
    budgets/
    forecasting/     #   Forecast engine + screens
    ai_assistant/    #   Chatbot + recommendation center
    analytics/       #   Charts and reports
    reports/         #   PDF/CSV export
    notifications/   #   Notification center
    profile/         #   Profile hub
    settings/        #   Settings + 10-day analysis runner
    transactions/    #   Unified history
    shell/           #   Bottom navigation shell
    splash/
test/
  unit/              # Money, calculators, forecasting, engines, database
  widget/
  integration/
android/ ios/        # Platform shells
```

Each feature follows `data/` (repositories), `domain/` where needed, and `presentation/` or
`screens/` + `providers/`.

## Financial correctness

- All money is stored as **integer minor units** (`Money` in `core/utils/money.dart`). `double` is
  never used for accounting.
- Available balance = income − expenses − allocated savings. Savings transfers are excluded from
  ordinary expenses.
- Forecasting separates fixed (essential) from variable spending, excludes future-dated
  transactions, and treats upcoming recurring bills as obligations.
- Database writes that span records run inside transactions.

## Database

Drift tables: Users, Income, Expenses, ExpenseCategories, Savings, SavingsGoals, Budgets,
FinancialAnalysis, AppNotifications, Settings, PendingOperations (offline sync queue). Schema
versioning with migrations (`schemaVersion = 2` adds the sync queue and the monthly savings target).

## Getting started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generate Drift code
flutter run
```

Requirements: Flutter 3.x (Dart 3.5+), Android SDK for Android builds.

## Tests

```bash
flutter analyze
flutter test
```

The unit suite covers decimal-safe money arithmetic, available-balance and savings calculations,
financial health assessment, forecasting (averages, depletion, zero spending, preliminary data,
future-dated exclusion, recurring obligations), alert thresholds, intelligence engine insights,
savings recommendations and the Drift database (CRUD, relationships, duplicate protections).

## Build for Android

Debug APK:

```bash
flutter build apk --debug
```

Release APK:

```bash
flutter build apk --release
```

Android App Bundle (for Play Store):

```bash
flutter build appbundle --release
```

Outputs:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

For a signed release, configure a keystore in `android/key.properties` and reference it from
`android/app/build.gradle.kts`.

## Privacy

- Financial records are stored locally in an SQLite database on the device.
- The PIN hash and security settings live in encrypted secure storage.
- Nothing is transmitted unless you explicitly enable cloud AI or backend sync.
- You can export your data (PDF/CSV) and delete all data from Settings.

## Background analysis caveat

Android and iOS decide when background work actually runs. The 10-day analysis is scheduled as a
periodic Workmanager task and runs approximately every 10 days when the OS permits - not at an
exact time. Urgent salary-depletion alerts are computed immediately when transactions change, not
by the background task.
