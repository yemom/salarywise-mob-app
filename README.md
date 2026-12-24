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
- **Data-driven notifications**: spending thresholds, unusual spending,
  category budgets, salary depletion, savings progress and positive feedback,
  with deduplication and cooldowns to prevent spam.
- **Automatic 10-day analysis**: a Spring Scheduler sweep plus per-user rolling
  eligibility based on `lastAnalysisAt`, with pessimistic locking for multiple
  instances and controlled retries.
- **Decimal-safe accounting**: `BigDecimal`/`NUMERIC(19,2)` on the server and
  integer minor units on the client.

## Quick start

### Backend

```bash
cd salarywise_backend
docker compose up -d          # PostgreSQL + Redis
mvn spring-boot:run           # API on :8080/api/v1
mvn test                     # 18 tests (H2, no external services needed)
```

### Mobile

```bash
cd salarywise_ai
flutter pub get
dart run build_runner build
flutter test                 # 126 tests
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
