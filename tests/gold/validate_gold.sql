-- =====================================================
-- FinDataFlow GOLD VALIDATION
-- =====================================================


-- 1. VERIFY GOLD DATABASE EXISTS

SELECT throwIf(
    count() != 1,
    'Gold validation failed: Database does not exist'
)
FROM system.databases
WHERE name = 'gold';


-- 2. VERIFY ALL THREE GOLD TABLES EXIST

SELECT throwIf(
    count() != 3,
    'Gold validation failed: Expected three Gold tables'
)
FROM system.tables
WHERE database = 'gold'
  AND name IN (
      'daily_transaction_metrics',
      'daily_account_metrics',
      'daily_portfolio_metrics'
  );


-- 3. VERIFY EXPECTED RECORD COUNTS

SELECT throwIf(
    countIf(actual_rows != expected_rows) > 0,
    'Gold validation failed: Incorrect record counts'
)
FROM
(
    SELECT
        'daily_transaction_metrics' AS table_name,
        count() AS actual_rows,
        21 AS expected_rows
    FROM gold.daily_transaction_metrics

    UNION ALL

    SELECT
        'daily_account_metrics',
        count(),
        21
    FROM gold.daily_account_metrics

    UNION ALL

    SELECT
        'daily_portfolio_metrics',
        count(),
        315
    FROM gold.daily_portfolio_metrics
);


-- 4. VERIFY TRANSACTION AGGREGATION UNIQUENESS

SELECT throwIf(
    count() > 0,
    'Gold validation failed: Duplicate transaction aggregates'
)
FROM
(
    SELECT organisation_id, processing_date
    FROM gold.daily_transaction_metrics
    GROUP BY organisation_id, processing_date
    HAVING count() > 1
);


-- 5. VERIFY ACCOUNT AGGREGATION UNIQUENESS

SELECT throwIf(
    count() > 0,
    'Gold validation failed: Duplicate account aggregates'
)
FROM
(
    SELECT organisation_id, processing_date
    FROM gold.daily_account_metrics
    GROUP BY organisation_id, processing_date
    HAVING count() > 1
);


-- 6. VERIFY PORTFOLIO AGGREGATION UNIQUENESS

SELECT throwIf(
    count() > 0,
    'Gold validation failed: Duplicate portfolio aggregates'
)
FROM
(
    SELECT organisation_id, processing_date, portfolio_id
    FROM gold.daily_portfolio_metrics
    GROUP BY organisation_id, processing_date, portfolio_id
    HAVING count() > 1
);


-- 7. VERIFY ORGANISATION AND DATE COVERAGE

SELECT throwIf(
    uniqExact(organisation_id) != 3
    OR uniqExact(processing_date) != 7,
    'Gold validation failed: Missing organisations or dates'
)
FROM gold.daily_transaction_metrics;


-- 8. VERIFY TRANSACTION METRICS MATCH SILVER

SELECT throwIf(
    countIf(
        gold_count != silver_count
        OR gold_amount != silver_amount
    ) > 0,
    'Gold validation failed: Transaction metrics mismatch'
)
FROM
(
    SELECT
        s.organisation_id,
        s.processing_date,
        s.silver_count,
        s.silver_amount,
        g.transaction_count AS gold_count,
        g.total_amount AS gold_amount
    FROM
    (
        SELECT
            organisation_id,
            processing_date,
            count() AS silver_count,
            sum(amount) AS silver_amount
        FROM silver.transactions
        GROUP BY organisation_id, processing_date
    ) AS s
    LEFT JOIN gold.daily_transaction_metrics AS g
        ON s.organisation_id = g.organisation_id
       AND s.processing_date = g.processing_date
);


-- 9. VERIFY ACCOUNT METRICS MATCH SILVER

SELECT throwIf(
    countIf(
        gold_total != silver_total
        OR gold_active != silver_active
        OR gold_suspended != silver_suspended
        OR gold_closed != silver_closed
    ) > 0,
    'Gold validation failed: Account metrics mismatch'
)
FROM
(
    SELECT
        s.organisation_id,
        s.processing_date,
        s.silver_total,
        s.silver_active,
        s.silver_suspended,
        s.silver_closed,
        g.total_accounts AS gold_total,
        g.active_accounts AS gold_active,
        g.suspended_accounts AS gold_suspended,
        g.closed_accounts AS gold_closed
    FROM
    (
        SELECT
            organisation_id,
            processing_date,
            count() AS silver_total,
            countIf(account_status = 'ACTIVE') AS silver_active,
            countIf(account_status = 'SUSPENDED') AS silver_suspended,
            countIf(account_status = 'CLOSED') AS silver_closed
        FROM silver.accounts
        GROUP BY organisation_id, processing_date
    ) AS s
    LEFT JOIN gold.daily_account_metrics AS g
        ON s.organisation_id = g.organisation_id
       AND s.processing_date = g.processing_date
);


-- 10. VERIFY PORTFOLIO METRICS MATCH SILVER

SELECT throwIf(
    countIf(
        gold_holdings != silver_holdings
        OR gold_quantity != silver_quantity
        OR gold_market_value != silver_market_value
    ) > 0,
    'Gold validation failed: Portfolio metrics mismatch'
)
FROM
(
    SELECT
        s.organisation_id,
        s.processing_date,
        s.portfolio_id,
        s.silver_holdings,
        s.silver_quantity,
        s.silver_market_value,
        g.total_holdings AS gold_holdings,
        g.total_quantity AS gold_quantity,
        g.total_market_value AS gold_market_value
    FROM
    (
        SELECT
            organisation_id,
            processing_date,
            portfolio_id,
            count() AS silver_holdings,
            sum(quantity) AS silver_quantity,
            sum(market_value) AS silver_market_value
        FROM silver.holdings
        GROUP BY organisation_id, processing_date, portfolio_id
    ) AS s
    LEFT JOIN gold.daily_portfolio_metrics AS g
        ON s.organisation_id = g.organisation_id
       AND s.processing_date = g.processing_date
       AND s.portfolio_id = g.portfolio_id
);