-- =====================================================
-- FinDataFlow GOLD AGGREGATIONS
-- Source: Silver Tables
-- Destination: Gold Tables
-- =====================================================


-- =====================================================
-- 1. DAILY TRANSACTION METRICS
-- =====================================================

TRUNCATE TABLE gold.daily_transaction_metrics;

INSERT INTO gold.daily_transaction_metrics
(
    organisation_id,
    processing_date,
    transaction_count,
    total_amount,
    completed_transactions,
    pending_transactions,
    failed_transactions
)
SELECT
    organisation_id,
    processing_date,

    count() AS transaction_count,

    sum(amount) AS total_amount,

    countIf(
        transaction_status = 'COMPLETED'
    ) AS completed_transactions,

    countIf(
        transaction_status = 'PENDING'
    ) AS pending_transactions,

    countIf(
        transaction_status = 'FAILED'
    ) AS failed_transactions

FROM silver.transactions

GROUP BY
    organisation_id,
    processing_date;


-- =====================================================
-- 2. DAILY PORTFOLIO METRICS
-- =====================================================

TRUNCATE TABLE gold.daily_portfolio_metrics;

INSERT INTO gold.daily_portfolio_metrics
(
    organisation_id,
    processing_date,
    portfolio_id,
    account_id,
    total_holdings,
    total_quantity,
    total_market_value
)
SELECT
    p.organisation_id,
    p.processing_date,
    p.portfolio_id,
    p.account_id,

    count(h.holding_id) AS total_holdings,

    sum(h.quantity) AS total_quantity,

    sum(h.market_value) AS total_market_value

FROM silver.portfolios AS p

INNER JOIN silver.holdings AS h
    ON p.organisation_id = h.organisation_id
    AND p.processing_date = h.processing_date
    AND p.portfolio_id = h.portfolio_id

GROUP BY
    p.organisation_id,
    p.processing_date,
    p.portfolio_id,
    p.account_id;


-- =====================================================
-- 3. DAILY ACCOUNT METRICS
-- =====================================================

TRUNCATE TABLE gold.daily_account_metrics;

INSERT INTO gold.daily_account_metrics
(
    organisation_id,
    processing_date,
    total_accounts,
    active_accounts,
    suspended_accounts,
    closed_accounts
)
SELECT
    organisation_id,
    processing_date,

    count() AS total_accounts,

    countIf(
        account_status = 'ACTIVE'
    ) AS active_accounts,

    countIf(
        account_status = 'SUSPENDED'
    ) AS suspended_accounts,

    countIf(
        account_status = 'CLOSED'
    ) AS closed_accounts

FROM silver.accounts

GROUP BY
    organisation_id,
    processing_date;