# SalaryWise AI - Spring Boot Backend

Intelligent personal salary and expense management backend with AI financial
intelligence, forecasting, data-driven notifications and offline synchronization.

## Stack

- Java 21, Spring Boot 3.3
- Spring Security + JWT (access & refresh tokens)
- Spring Data JPA + Hibernate
- PostgreSQL + Flyway migrations
- Redis (caching / distributed coordination)
- Firebase Admin SDK (FCM push)
- Spring Scheduler (10-day analysis)
- OpenPDF (report export), Maven

## Requirements

- JDK 21+
- Maven 3.9+
- PostgreSQL 14+ (or Docker)
- Redis (optional in development)

## Quick start

```bash
# 1. Start PostgreSQL and Redis
docker compose up -d

# 2. Configure environment (optional - defaults match docker-compose)
export JWT_SECRET="<base64-encoded 32+ byte secret>"
export FIREBASE_CREDENTIALS_PATH="/path/to/service-account.json"

# 3. Run
mvn spring-boot:run
```

The API is served at `http://localhost:8080/api/v1` and Flyway creates the
schema automatically on first start.

## Tests

```bash
mvn test
```

Tests use H2 in PostgreSQL compatibility mode, so they run without external
services. They cover authentication, user data isolation, salary duplicate
prevention, the notification engine (thresholds, escalation, deduplication,
depletion), the rolling 10-day analysis eligibility and offline sync
idempotency.

### Live API smoke test

With PostgreSQL running (`docker compose up -d postgres`) and the backend
started:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/api-smoke-test.ps1 -BaseUrl http://localhost:8080/api/v1
```

It registers a user, verifies 401 for anonymous calls, creates income with
idempotency (409 on retry), records an expense, and checks the dashboard, AI
forecast, recommendations, chatbot, notifications, sync pull and monthly report
endpoints against real data.

## Configuration

| Property | Default | Description |
|---|---|---|
| `server.port` | 8080 | HTTP port |
| `spring.datasource.*` | localhost:5432/salarywise | PostgreSQL connection |
| `spring.data.redis.host` | localhost | Redis host |
| `jwt.secret` | dev fallback | Base64 or plain 32+ char secret |
| `jwt.expiration-ms` | 86400000 | Access token lifetime |
| `jwt.refresh-expiration-ms` | 604800000 | Refresh token lifetime |
| `firebase.credentials.path` | empty | Firebase Admin service account JSON |
| `notification.dedup-window-minutes` | 120 | Duplicate suppression window |
| `ai.enabled` | false | Enable external LLM provider |

## API overview (base `/api/v1`)

### Auth
- `POST /auth/register` - create account (returns JWT + refresh token)
- `POST /auth/login`
- `POST /auth/refresh?refreshToken=...`
- `POST /auth/logout`
- `POST /auth/forgot-password?email=...`

### Users
- `GET|PUT|DELETE /users/me`

### Income / Expenses / Savings / Budgets / Categories
- `/income` CRUD (`Idempotency-Key` header supported)
- `/expenses` CRUD + `/expenses/summary`
- `/expense-categories` CRUD
- `/savings` CRUD, `/savings/goals` CRUD
- `/budgets` CRUD + `/budgets/summary`

### Dashboard
- `GET /dashboard/summary?start=&end=`
- `GET /dashboard/monthly-overview?start=&end=`
- `GET /dashboard/spending-categories?start=&end=`

### AI
- `GET /ai/analysis/latest`
- `POST /ai/analysis/run`
- `GET /ai/analysis/history`
- `GET /ai/recommendations`
- `GET /ai/forecast`
- `POST /ai/chat` body `{"question": "..."}`

### Notifications
- `GET /notifications?page=&size=`, `GET /notifications/unread`
- `PUT /notifications/{id}/read`, `PUT /notifications/read-all`
- `GET|PUT /notifications/preferences`
- `POST /notifications/register-device`
- `DELETE /notifications/unregister-device`

### Reports
- `GET /reports/monthly?year=&month=`
- `GET /reports/annual?year=`
- `GET /reports/expenses?start=&end=`
- `GET /reports/savings?start=&end=`
- `GET /reports/export/expenses.csv?start=&end=`
- `GET /reports/export/savings.csv?start=&end=`
- `GET /reports/export/report.pdf?start=&end=&title=`

### Sync (offline-first)
- `POST /sync/push` - apply queued client operations idempotently
- `GET /sync/pull?since=` - changes since a timestamp

## Financial intelligence

- `ForecastingService` - average daily/weekly spending, predicted remaining
  expenses, projected end balance, depletion date and confidence based on
  available history (never a misleading forecast without history).
- `FinancialNotificationEngine` - threshold (70/85/95%), category budget,
  anomaly, depletion, savings progress and positive feedback rules. Every
  notification is persisted before delivery, deduplicated by key and cooldown.
- `ScheduledFinancialAnalysisService` - cron sweep every 10 days; the real
  rolling 10-day eligibility is decided per user from `lastAnalysisAt` with a
  pessimistic row lock so multiple instances never double-process a user.
  Failures are logged and retried on the next sweep without advancing the
  timestamp.
- `AnomalyDetectionService`, `RecommendationService`, `ChatbotService` - all
  grounded in the authenticated user's real records. The chatbot is read-only
  and can never modify transactions.

All money is `BigDecimal` / `NUMERIC(19,2)` - never floating point.

## Security notes

- The user identity always comes from the verified JWT security context
  (`@CurrentUser` argument resolver), never from client-supplied ids.
- Passwords are BCrypt-hashed (cost 12).
- Every financial query is scoped by the authenticated user id.
- Error responses never leak stack traces or whether an email exists.

## Firebase Cloud Messaging

1. Create a Firebase project and a service account key.
2. Set `firebase.credentials.path` to the JSON key and `firebase.credentials.project-id`.
3. Without credentials the backend still runs: notifications are stored in the
   database for in-app delivery and push is reported as unavailable.

## Production deployment

```bash
mvn clean package -DskipTests
java -jar target/salarywise-backend-1.0.0.jar \
  --spring.profiles.active=prod \
  --JWT_SECRET=... 
```

Run behind a TLS-terminating reverse proxy, restrict CORS origins, and back up
PostgreSQL regularly.
