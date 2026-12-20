-- =====================================================
-- FinDataFlow GOLD LAYER
-- Create Gold Databases and Tables
-- =====================================================

CREATE DATABASE IF NOT EXISTS gold;


-- =====================================================
-- 1. DAILY TRANSACTION METRICS
-- =====================================================

CREATE TABLE IF NOT EXISTS gold.daily_transaction_metrics
(
    organisation_id String,
    processing_date Date,
    transaction_count UInt64,
    total_amount Decimal(38,2),
    completed_transactions UInt64,
    pending_transactions UInt64,
    failed_transactions UInt64
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date);


-- =====================================================
-- 2. DAILY PORTFOLIO METRICS
-- =====================================================

CREATE TABLE IF NOT EXISTS gold.daily_portfolio_metrics
(
    organisation_id String,
    processing_date Date,
    portfolio_id String,
    account_id String,
    total_holdings UInt64,
    total_quantity Decimal(38,4),
    total_market_value Decimal(38,2)
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date, portfolio_id);


-- =====================================================
-- 3. DAILY ACCOUNT METRICS
-- =====================================================

CREATE TABLE IF NOT EXISTS gold.daily_account_metrics
(
    organisation_id String,
    processing_date Date,
    total_accounts UInt64,
    active_accounts UInt64,
    suspended_accounts UInt64,
    closed_accounts UInt64
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(processing_date)
ORDER BY (organisation_id, processing_date);