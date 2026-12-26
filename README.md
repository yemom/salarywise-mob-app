# SalaryWise AI

**Offline-first personal salary, cash-flow, and expense intelligence platform** built with **Flutter**, **Native Android (Kotlin)**, **Drift/SQLite**, and an optional **Spring Boot + PostgreSQL** synchronization backend.

SalaryWise AI is engineered for salary earners—particularly in mobile-money and SMS-alert-driven banking ecosystems (such as Ethiopia's **Telebirr**, **Commercial Bank of Ethiopia**, and **Awash Bank**)—who need accurate, cycle-aware financial visibility without sacrificing privacy or requiring constant internet connectivity.

```text
salary managment/
├── salarywise_ai/        # Flutter mobile client (SQLite/Drift source of truth, native Android SMS, on-device AI)
└── salarywise_backend/   # Optional Spring Boot 3 REST API (PostgreSQL, Flyway, Redis, JWT, FCM, 10-day scheduler)
```

---

## 1. The Problem SalaryWise AI Solves

Most personal finance apps fail salaried users in four concrete ways:

1. **Mid-cycle salary depletion ("month-end crunch")**
   Calendar-month trackers ignore a user's actual payday (`salaryPaymentDate`, days `1–31`) and fail to warn early when daily variable spending outpaces remaining disposable balance before the next paycheck.
2. **High friction of manual entry vs. SMS-based banking**
   Users receive transaction alerts via bank and mobile-money SMS (Telebirr, CBE, Awash Bank), but copying amounts, fees, VAT, and references by hand is tedious—while naive SMS readers drop messages when the app is backgrounded, duplicate transactions on retry, or upload raw SMS text to third-party servers.
3. **Accounting distortions in automated tracking**
   Generic trackers corrupt net cash-flow by:
   - Treating **own-account transfers** (moving money between one's own bank and mobile wallet) as income or expenses.
   - Auto-classifying every incoming transfer as **salary**.
   - Failing to link **refunds and reversals** back to their original transactions, or allowing over-refunds.
   - Using floating-point arithmetic (`double`), causing rounding drift.
4. **Cloud dependency & privacy risk**
   Requiring an active backend or internet connection to log expenses, view forecasts, or receive alerts breaks offline usability and exposes sensitive banking data.

### How SalaryWise AI Solves It

- **SQLite is the local source of truth**: Every core workflow—onboarding, PIN/biometric lock, manual entry, SMS parsing, review, forecasting, savings recommendations, 10-day analysis, and local notifications—works **100% offline** with zero backend dependency.
- **Reliable on-device SMS pipeline**: Incoming banking SMS messages are persisted natively before acknowledgement, parsed locally on-device, deduplicated across live/queued/manual/sync paths, and never uploaded as raw SMS bodies.
- **Strict integer accounting**: All monetary values are stored and calculated in integer minor units (`int` on client, `BigDecimal` / `NUMERIC(19,2)` on server), with separate tables for own-account transfers and linked refunds/reversals.
- **Actionable, transparent intelligence**: Forecasts and savings recommendations are computed strictly from confirmed local records, report confidence levels, and refuse to fabricate predictions when history is insufficient.

---

## 2. Technology Stack

### Mobile Client (`salarywise_ai`)

| Layer | Technologies & Packages |
|---|---|
| **Framework & Language** | Flutter, Dart (`sdk: ^3.12.2`), Material 3 (Google Stitch fintech design system) |
| **State Management & Routing** | `flutter_riverpod` (`^2.5.1`), `go_router` (`^14.2.0`) |
| **Local Persistence (Source of Truth)** | `drift` (`^2.24.0`), `sqlite3_flutter_libs` (`^0.5.24`), `drift_dev`, `build_runner` |
| **Native Android Integration** | Kotlin `BroadcastReceiver` (`SmsReceiver`), `MethodChannel` / `EventChannel` (`SmsPlugin`), `SharedPreferences` durable queue |
| **Background & Local Alerts** | `workmanager` (`^0.10.0`), `flutter_local_notifications` (`^18.0.0`) |
| **Security & Biometrics** | `flutter_secure_storage` (`^9.2.2`), `local_auth` (`^3.0.4`), `crypto` (`^3.0.3` SHA-256 PIN hashing) |
| **Networking & Optional Push** | `dio` (`^5.7.0`), `connectivity_plus` (`^6.0.5`), `firebase_core`, `firebase_messaging` |
| **Visualization & Exports** | `fl_chart` (`^0.69.0`), `pdf` (`^3.11.0`), `csv` (`^6.0.0`), `intl` (`^0.19.0`) |

### Backend Service (`salarywise_backend` — Optional Sync & Push)

| Layer | Technologies & Dependencies |
|---|---|
| **Runtime & Framework** | Java 21, Spring Boot `3.3.5` (Web, Security, Data JPA, Validation, Actuator, Mail) |
| **Database & Migrations** | PostgreSQL, Flyway (`flyway-core`, `flyway-database-postgresql`), H2 (isolated test profile) |
| **Caching & Scheduling Coordination** | Spring Data Redis (`spring-boot-starter-data-redis`) |
| **Authentication & Mapping** | Stateless JWT (`jjwt 0.12.3`), `mapstruct 1.6.3` |
| **Push Notifications** | Firebase Admin SDK (`9.3.0`, gracefully disabled when credentials are absent) |

---

## 3. Architecture & Core Subsystems

### 3.1 Offline-First Data & Synchronization

- **Local-First Writes**: All confirmed income, expenses, own-account transfers, adjustments, budgets, savings goals, and analysis reports are written directly to Drift/SQLite.
- **Idempotent Cloud Sync**: When authenticated and online, `SyncService` pushes queued `pending_operations` with client-generated UUIDs (`clientId`) to `/sync/push`. The backend tracks `ProcessedRequest` (`userId` + `idempotencyKey`) in isolated transactions (`PROPAGATION_REQUIRES_NEW`) so network retries never duplicate financial records.
- **Privacy Guarantee**: Raw SMS text is **never** sent to the backend; only user-confirmed structured ledger records may sync.

### 3.2 Native Android SMS Queue Lifecycle

```text
Android SMS_RECEIVED
  └─▶ SmsReceiver.onReceive()
        └─▶ SmsPlugin.persistSms()  [synchronized queueLock + SharedPreferences commit()]
              ├─ (if engine alive) ─▶ EventChannel stream ─┐
              └─ (on init / resume / manual recovery) ──────┴─▶ SmsIntegrationService.processQueueItem()
                                                                  ├─ stored / duplicate / otp / unsupported / invalid / dead-letter ─▶ ackSms(key)
                                                                  ├─ temporarilyFailed (DB error) ─────────────────────────────────▶ unacked (retry next drain)
                                                                  └─ parseFailed ──▶ sms_dead_letters (exponential backoff up to maxRetries)
                                                                                        └─▶ dead_letter (needsManualReview=true) ──▶ ackSms(key)
```

- **Persist-before-ack**: Native queue items are never removed until Flutter persists the outcome in Drift.
- **Dead-letter & masked diagnostics**: Repeated parse failures transition to `sms_dead_letters` with 6+ digit numbers masked (`***123`) and previews truncated to 120 characters, allowing users to **Retry** or **Dismiss** from the **Needs Attention** tab.
- **Separate Permissions & Manual Fallback**: `RECEIVE_SMS`, `READ_SMS` (optional inbox scan), and `POST_NOTIFICATIONS` are requested independently with `permanentlyDenied` detection and deep-linking to Android App Settings. Full **Manual SMS Import** (paste) works even when all SMS permissions are denied.
- **Android Stopped-State Behavior**: If a user explicitly force-stops the app in Android Settings, Android blocks broadcast delivery (`SMS_RECEIVED`) until the user next opens the app. Background delivery while the process is alive and resume-based `drainNow()` recovery operate normally.

### 3.3 Financial Accounting & Schema (Drift v4)

- **Monetary Precision**: Integer minor units across all tables (`amount`, `amountMinor`, `serviceFeeMinor`, `vatMinor`, `additionalFeesMinor`).
- **Cross-Source Deduplication**: Unique `dedup_key` indexes on `sms_pending_transactions`, `income(dedup_key)`, and `expenses(dedup_key)` prevent duplicates across live SMS, queued SMS, manual entry, and backend sync.
- **Own-Account Transfers (`own_account_transfers`)**: Excluded from income and expense totals; if a real transfer fee applies, it is recorded as a separate expense linked via `feeExpenseId`.
- **Refunds & Reversals (`transaction_adjustments`)**: Linked to `originalLedgerType` + `originalLedgerId`, enforcing `adjustedAmountMinor <= remainingAmountMinor` so refunds cannot exceed the original transaction or inflate salary. `FinancialContextAssembler` nets confirmed adjustments out before running analysis.
- **Atomic Confirmation**: Pending SMS confirmation validates classification, checks duplicate identity, inserts the ledger/transfer/adjustment record, and updates pending status in a single Drift transaction.

### 3.4 Financial Intelligence, 10-Day Analysis & Notifications

- **Cycle-Aware Snapshot & Forecasting (`LocalFinancialEngine`, `ForecastingEngine`)**: Computes spendable balance, daily/weekly spending averages, category breakdowns, month-over-month deltas, projected end-of-cycle balance, and depletion risk using confirmed records only—displaying an insufficient-history notice when data is sparse.
- **Savings Recommendations (`SavingsRecommendationEngine`)**: Grounded in real income, essential vs. discretionary spend, and savings targets; never recommends saving money required for essential obligations.
- **10-Day Scheduled Analysis (`AnalysisRunnerCore`, `BackgroundService`)**: Runs via Workmanager and performs overdue-analysis recovery when the app opens if `>= 10` days have elapsed since the last persisted `FinancialAnalysis`.
- **Local Notification Engine (`LocalNotificationEngine`)**:
  - Evaluates spending thresholds, depletion risk, anomalies, savings progress, positive feedback, and the mandatory **Critical 10% Remaining Income Alert** (`LOW_BALANCE_10_PERCENT_{userId}_{periodId}` with recovery tracking).
  - Respects deduplication cooldowns, user-configured **quiet hours** (`quietHoursStart`–`quietHoursEnd`), and **per-category opt-outs** while still persisting alert history in `app_notifications`.

---

## 4. Security & Privacy

- **Zero raw SMS retention/upload**: `SmsPendingTransactions.rawMessage` is stored as `null`; dead-letter diagnostics mask long digit sequences.
- **Cleartext traffic disabled**: `android:usesCleartextTraffic="false"` in `AndroidManifest.xml`.
- **Local PIN & Biometrics**: Salted SHA-256 PIN verification via `PinService` + `flutter_secure_storage` and optional biometric unlock via `local_auth`.
- **Backend isolation**: JWT authentication with ownership checks (`ensureOwner`) on all sync and CRUD operations.

---

## 5. Quick Start & Verification

### Prerequisites

- **Mobile**: Flutter SDK, Dart `^3.12.2`, Android SDK
- **Backend**: Java 21 (`JDK 21`), Maven (or `./mvnw`), Docker (for PostgreSQL + Redis in production/dev mode)

### Backend

```bash
cd salarywise_backend
docker compose up -d          # Start PostgreSQL + Redis
./mvnw spring-boot:run        # Start API on :8080/api/v1
./mvnw test                   # Run 26 integration & security tests (H2 in-memory)
```

### Mobile

```bash
cd salarywise_ai
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart analyze
flutter analyze
flutter test --reporter expanded   # 186 unit, DB migration, SMS queue & widget tests
flutter build apk --debug
flutter build apk --release
flutter run
```

*(Windows note: If `HTTP_PROXY`/`HTTPS_PROXY` is set in the shell, ensure `NO_PROXY=127.0.0.1,localhost` so the Flutter test runner can connect to the local VM service.)*

---

## 6. Suggested Demo Flow

1. **Setup**: Launch the app → Onboarding → Financial Setup (salary, currency, `salaryPaymentDate`) → set a local PIN.
2. **Offline Ledger & SMS**:
   - Add manual income/expenses from the Dashboard (`+`), or open **Settings → SMS Integration**.
   - Grant `RECEIVE_SMS` (or use **Manual SMS Import** without granting permissions) and import a Telebirr, CBE, or Awash Bank message.
   - Review in **Pending Review**: classify as Salary, Other Income, Expense, Own-Account Transfer, Refund, or Reversal and confirm atomically.
3. **On-Device AI & Notifications**:
   - Open the **AI** tab and ask *"When will my salary run out?"*.
   - Inspect **Analytics**, **Salary Forecast**, and **Savings Recommendations**.
   - In **Settings**, adjust thresholds or quiet hours and tap **Run analysis now** to trigger the local notification engine.
4. **Optional Cloud Sync**: Start `salarywise_backend`, open **Profile → Sign in**, and sync confirmed records without affecting offline availability.
