-- FinDataFlow Silver Layer
CREATE DATABASE IF NOT EXISTS silver;


-- 1. CONTACTS

CREATE TABLE IF NOT EXISTS silver.contacts
(
    organisation_id String,
    processing_date Date,
    contact_id String,
    first_name String,
    last_name String,
    email String,
    phone String,
    country String,
    customer_type String,
    created_at DateTime64(3),
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, contact_id);


-- 2. ADVISORS

CREATE TABLE IF NOT EXISTS silver.advisors
(
    organisation_id String,
    processing_date Date,
    advisor_id String,
    first_name String,
    last_name String,
    email String,
    department String,
    advisor_status String,
    hire_date Date,
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, advisor_id);


-- 3. SECURITIES

CREATE TABLE IF NOT EXISTS silver.securities
(
    organisation_id String,
    processing_date Date,
    security_id String,
    security_name String,
    ticker_symbol String,
    security_type String,
    exchange String,
    currency String,
    sector String,
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, security_id);


-- 4. ACCOUNTS

CREATE TABLE IF NOT EXISTS silver.accounts
(
    organisation_id String,
    processing_date Date,
    account_id String,
    contact_id String,
    advisor_id String,
    account_type String,
    account_status String,
    opening_date Date,
    currency String,
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, account_id);


-- 5. PORTFOLIOS

CREATE TABLE IF NOT EXISTS silver.portfolios
(
    organisation_id String,
    processing_date Date,
    portfolio_id String,
    account_id String,
    portfolio_name String,
    portfolio_type String,
    risk_level String,
    base_currency String,
    created_at DateTime64(3),
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, portfolio_id);


-- 6. TRANSACTIONS

CREATE TABLE IF NOT EXISTS silver.transactions
(
    organisation_id String,
    processing_date Date,
    transaction_id String,
    account_id String,
    transaction_type String,
    amount Decimal(18,2),
    currency String,
    transaction_date Date,
    transaction_status String,
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, transaction_id);


-- 7. HOLDINGS

CREATE TABLE IF NOT EXISTS silver.holdings
(
    organisation_id String,
    processing_date Date,
    holding_id String,
    portfolio_id String,
    security_id String,
    quantity Decimal(18,4),
    average_cost Decimal(18,4),
    market_price Decimal(18,4),
    market_value Decimal(18,2),
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, holding_id);


-- 8. TRADES

CREATE TABLE IF NOT EXISTS silver.trades
(
    organisation_id String,
    processing_date Date,
    trade_id String,
    portfolio_id String,
    security_id String,
    trade_type String,
    quantity Decimal(18,4),
    price Decimal(18,4),
    trade_amount Decimal(18,2),
    trade_date Date,
    trade_status String,
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, trade_id);


-- 9. FEE SCHEDULES

CREATE TABLE IF NOT EXISTS silver.fee_schedules
(
    organisation_id String,
    processing_date Date,
    fee_schedule_id String,
    portfolio_id String,
    fee_type String,
    fee_percentage Decimal(8,4),
    minimum_fee Decimal(18,2),
    effective_date Date,
    expiry_date Nullable(Date),
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, fee_schedule_id);


-- 10. STATEMENTS

CREATE TABLE IF NOT EXISTS silver.statements
(
    organisation_id String,
    processing_date Date,
    statement_id String,
    account_id String,
    statement_date Date,
    period_start Date,
    period_end Date,
    opening_balance Decimal(18,2),
    closing_balance Decimal(18,2),
    currency String,
    updated_at DateTime64(3)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, statement_id);