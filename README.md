# SalaryWise AI

Intelligent personal salary and expense management platform: a Flutter mobile
app with offline-first storage and on-device AI, plus a Spring Boot backend for
synchronization, server-side financial intelligence and push notifications.

```
salary managment/
├── salarywise_ai/        # Flutter application (offline-first, on-device AI)
└── salarywise_backend/   # Spring Boot REST API (PostgreSQL, JWT, FCM, scheduler)
```

## Highlights

- **Offline-first**: SQLite (Drift) is the local source of truth; writes sync to
  PostgreSQL via an idempotent operation queue when online.
- **AI financial intelligence**: salary depletion forecasting with confidence,
  spending anomaly detection, savings recommendations, risk scoring and a
  grounded chatbot - all computable on-device without any cloud AI.
- **Data-driven notifications & Critical 10% Alert**: spending thresholds,
  unusual spending, category budgets, salary depletion, savings progress,
  positive feedback, and a mandatory **Critical 10% Remaining Income Alert**
  (`LOW_BALANCE_10_PERCENT_{userId}_{salaryPeriodId}` with recovery tracking)
  delivered on Android channel `salarywise_critical_alerts` (max importance,
  sound, custom vibration pattern) offline and via FCM.
- **Google Stitch UI**: Material 3 fintech design system (`#0F172A` dark navy
  hero cards, `#0052FF` cobalt accents, `#F8FAFC` light surface, 5-tab bottom
  navigation with centered AI button, dark PIN/Biometric lock).
- **Automatic 10-day analysis**: a Spring Scheduler sweep plus per-user rolling
  eligibility based on `lastAnalysisAt`, with pessimistic locking for multiple
  instances and controlled retries.
- **Cycle-aware, decimal-safe accounting**: active salary periods respect each
  user's `salaryPaymentDate` (1–31); only `received` income counts toward
  spendable balance; `BigDecimal`/`NUMERIC(19,2)` on the server and integer
  minor units on the client.

## Quick start

### Backend

```bash
cd salarywise_backend
docker compose up -d          # PostgreSQL + Redis
mvn spring-boot:run           # API on :8080/api/v1
mvn test                     # 24 tests (H2, no external services needed)
```

### Mobile

```bash
cd salarywise_ai
flutter pub get
dart run build_runner build
flutter analyze --no-pub
flutter test                 # Includes Scenarios A-F for 10% critical alert
flutter build apk --release  # Android release APK
flutter run
```

See each project's README for configuration, API reference and deployment
details.

## Suggested demo flow

1. Launch the app → onboarding → financial setup (salary, currency, payment day)
   → create a PIN.
2. Add income and expenses from the dashboard (+ button).
3. Open the AI tab and ask "When will my salary run out?".
4. Check Analytics, Salary forecast and AI recommendations.
5. In Settings, set thresholds and press **Run analysis now** - the local
   notification engine will alert you and the analysis is stored.
6. Start the backend, open Profile → Sign in for sync to synchronize records.
