-- V1__init_schema.sql
-- SalaryWise AI initial schema.
-- All monetary amounts use NUMERIC(19,2) (BigDecimal-safe). No floating point.

CREATE TABLE users (
    id                     BIGSERIAL PRIMARY KEY,
    full_name              VARCHAR(200) NOT NULL,
    email                  VARCHAR(200) NOT NULL UNIQUE,
    password_hash          VARCHAR(255) NOT NULL,
    currency               VARCHAR(10) NOT NULL DEFAULT 'ETB',
    salary_amount          NUMERIC(19,2) NOT NULL DEFAULT 0,
    salary_frequency       VARCHAR(20) NOT NULL DEFAULT 'monthly',
    salary_payment_date    INTEGER NOT NULL DEFAULT 1,
    monthly_savings_target NUMERIC(19,2) NOT NULL DEFAULT 0,
    active                 BOOLEAN NOT NULL DEFAULT TRUE,
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role    VARCHAR(20) NOT NULL,
    PRIMARY KEY (user_id, role)
);

CREATE TABLE savings_goals (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title              VARCHAR(200) NOT NULL,
    target_amount      NUMERIC(19,2) NOT NULL,
    current_amount     NUMERIC(19,2) NOT NULL DEFAULT 0,
    target_date        DATE,
    status             VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE incomes (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title              VARCHAR(200) NOT NULL,
    amount             NUMERIC(19,2) NOT NULL,
    category           VARCHAR(100) NOT NULL,
    transaction_date   TIMESTAMP NOT NULL,
    income_type        VARCHAR(50) NOT NULL,
    status             VARCHAR(50) NOT NULL DEFAULT 'received',
    description        TEXT,
    idempotency_key    VARCHAR(200),
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE expense_categories (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name               VARCHAR(100) NOT NULL,
    category_type      VARCHAR(20) NOT NULL DEFAULT 'variable',
    is_default         BOOLEAN NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user_id, name)
);

CREATE TABLE expenses (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id        BIGINT REFERENCES expense_categories(id) ON DELETE SET NULL,
    title              VARCHAR(200) NOT NULL,
    amount             NUMERIC(19,2) NOT NULL,
    transaction_date   TIMESTAMP NOT NULL,
    payment_method     VARCHAR(50) NOT NULL DEFAULT 'cash',
    description        TEXT,
    recurring          BOOLEAN NOT NULL DEFAULT FALSE,
    expense_type       VARCHAR(20) NOT NULL DEFAULT 'variable',
    idempotency_key    VARCHAR(200),
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE savings (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    amount             NUMERIC(19,2) NOT NULL,
    savings_type       VARCHAR(30) NOT NULL DEFAULT 'manual',
    goal_id            BIGINT REFERENCES savings_goals(id) ON DELETE SET NULL,
    transaction_date   TIMESTAMP NOT NULL,
    description        TEXT,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE budgets (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id        BIGINT REFERENCES expense_categories(id) ON DELETE SET NULL,
    category_name      VARCHAR(100) NOT NULL,
    allocated_amount   NUMERIC(19,2) NOT NULL,
    period_start       DATE NOT NULL,
    period_end         DATE NOT NULL,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE financial_analyses (
    id                     BIGSERIAL PRIMARY KEY,
    user_id                BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    analysis_date          TIMESTAMP NOT NULL,
    period_start           DATE NOT NULL,
    period_end             DATE NOT NULL,
    total_income           NUMERIC(19,2) NOT NULL DEFAULT 0,
    total_expenses         NUMERIC(19,2) NOT NULL DEFAULT 0,
    available_balance      NUMERIC(19,2) NOT NULL DEFAULT 0,
    average_daily_spending NUMERIC(19,2) NOT NULL DEFAULT 0,
    predicted_expenses     NUMERIC(19,2) NOT NULL DEFAULT 0,
    predicted_end_balance  NUMERIC(19,2) NOT NULL DEFAULT 0,
    predicted_depletion_date DATE,
    risk_level             VARCHAR(20) NOT NULL DEFAULT 'low',
    analysis_summary       TEXT,
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE notifications (
    id                     BIGSERIAL PRIMARY KEY,
    user_id                BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title                  VARCHAR(200) NOT NULL,
    message                TEXT NOT NULL,
    notification_type      VARCHAR(50) NOT NULL,
    priority               VARCHAR(20) NOT NULL DEFAULT 'INFO',
    related_category       VARCHAR(100),
    related_transaction_id BIGINT,
    actual_amount          NUMERIC(19,2),
    expected_amount        NUMERIC(19,2),
    currency               VARCHAR(10) NOT NULL DEFAULT 'ETB',
    deduplication_key      VARCHAR(200) NOT NULL,
    detected_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_read                BOOLEAN NOT NULL DEFAULT FALSE,
    delivery_status        VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    sent_at                TIMESTAMP
);

CREATE TABLE device_tokens (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    fcm_token          TEXT NOT NULL,
    device_type        VARCHAR(30) NOT NULL,
    active             BOOLEAN NOT NULL DEFAULT TRUE,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (fcm_token)
);

CREATE TABLE user_notification_preferences (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE UNIQUE,
    spending_alerts    BOOLEAN NOT NULL DEFAULT TRUE,
    savings_alerts     BOOLEAN NOT NULL DEFAULT TRUE,
    forecast_alerts    BOOLEAN NOT NULL DEFAULT TRUE,
    daily_summary      BOOLEAN NOT NULL DEFAULT FALSE,
    analysis_updates   BOOLEAN NOT NULL DEFAULT TRUE,
    warning_threshold  INTEGER NOT NULL DEFAULT 70,
    critical_threshold INTEGER NOT NULL DEFAULT 95,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE financial_analysis_schedule (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE UNIQUE,
    last_analysis_at   TIMESTAMP,
    next_analysis_at   TIMESTAMP,
    interval_days      INTEGER NOT NULL DEFAULT 10,
    status             VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE processed_requests (
    id                 BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    idempotency_key    VARCHAR(200) NOT NULL,
    request_path       VARCHAR(500) NOT NULL,
    response_status    INTEGER NOT NULL,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user_id, idempotency_key)
);

-- Indexes
CREATE INDEX idx_incomes_user_date ON incomes(user_id, transaction_date);
CREATE INDEX idx_incomes_user_type_date ON incomes(user_id, income_type, transaction_date);
CREATE INDEX idx_expenses_user_date ON expenses(user_id, transaction_date);
CREATE INDEX idx_expenses_user_category ON expenses(user_id, category_id);
CREATE INDEX idx_expenses_recurring ON expenses(user_id, recurring, transaction_date);
CREATE INDEX idx_savings_user_date ON savings(user_id, transaction_date);
CREATE INDEX idx_budgets_user_period ON budgets(user_id, period_start, period_end);
CREATE INDEX idx_financial_analyses_user_date ON financial_analyses(user_id, analysis_date);
CREATE INDEX idx_notifications_user_read ON notifications(user_id, is_read);
CREATE INDEX idx_notifications_dedup ON notifications(user_id, deduplication_key, detected_at);
CREATE INDEX idx_device_tokens_user ON device_tokens(user_id, active);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_schedule_eligibility ON financial_analysis_schedule(status, last_analysis_at);

-- Audit timestamp triggers (defense in depth alongside JPA auditing)
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_savings_goals_updated_at BEFORE UPDATE ON savings_goals FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_budgets_updated_at BEFORE UPDATE ON budgets FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_device_tokens_updated_at BEFORE UPDATE ON device_tokens FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_user_notification_preferences_updated_at BEFORE UPDATE ON user_notification_preferences FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_financial_analysis_schedule_updated_at BEFORE UPDATE ON financial_analysis_schedule FOR EACH ROW EXECUTE FUNCTION set_updated_at();
