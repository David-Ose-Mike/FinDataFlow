-- FinDataFlow Silver Validation

-- Verify 10 physical Silver tables
SELECT throwIf(
    count() != 10,
    'Silver validation failed: Expected 10 physical tables'
)
FROM system.tables
WHERE database = 'silver'
  AND engine = 'MergeTree';


-- Verify expected record counts
SELECT throwIf(
    countIf(actual_rows != expected_rows) > 0,
    'Silver validation failed: Unexpected record counts'
)
FROM
(
    SELECT 'accounts' AS table_name, count() AS actual_rows, 315 AS expected_rows
    FROM silver.accounts

    UNION ALL
    SELECT 'contacts', count(), 210
    FROM silver.contacts

    UNION ALL
    SELECT 'advisors', count(), 63
    FROM silver.advisors

    UNION ALL
    SELECT 'securities', count(), 126
    FROM silver.securities

    UNION ALL
    SELECT 'portfolios', count(), 315
    FROM silver.portfolios

    UNION ALL
    SELECT 'transactions', count(), 630
    FROM silver.transactions

    UNION ALL
    SELECT 'holdings', count(), 630
    FROM silver.holdings

    UNION ALL
    SELECT 'trades', count(), 630
    FROM silver.trades

    UNION ALL
    SELECT 'fee_schedules', count(), 315
    FROM silver.fee_schedules

    UNION ALL
    SELECT 'statements', count(), 315
    FROM silver.statements
);


-- Verify no duplicate business keys exist
SELECT throwIf(
    count() > 0,
    'Silver validation failed: Duplicate business keys detected'
)
FROM
(
    SELECT organisation_id, processing_date, account_id AS business_id
    FROM silver.accounts
    GROUP BY organisation_id, processing_date, account_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, contact_id
    FROM silver.contacts
    GROUP BY organisation_id, processing_date, contact_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, advisor_id
    FROM silver.advisors
    GROUP BY organisation_id, processing_date, advisor_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, security_id
    FROM silver.securities
    GROUP BY organisation_id, processing_date, security_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, portfolio_id
    FROM silver.portfolios
    GROUP BY organisation_id, processing_date, portfolio_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, transaction_id
    FROM silver.transactions
    GROUP BY organisation_id, processing_date, transaction_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, holding_id
    FROM silver.holdings
    GROUP BY organisation_id, processing_date, holding_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, trade_id
    FROM silver.trades
    GROUP BY organisation_id, processing_date, trade_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, fee_schedule_id
    FROM silver.fee_schedules
    GROUP BY organisation_id, processing_date, fee_schedule_id
    HAVING count() > 1

    UNION ALL
    SELECT organisation_id, processing_date, statement_id
    FROM silver.statements
    GROUP BY organisation_id, processing_date, statement_id
    HAVING count() > 1
);


-- Verify mandatory Silver column types
SELECT throwIf(
    count() != 30,
    'Silver validation failed: Incorrect mandatory column types'
)
FROM system.columns
WHERE database = 'silver'
  AND table IN (
      'accounts', 'contacts', 'advisors', 'securities',
      'portfolios', 'transactions', 'holdings',
      'trades', 'fee_schedules', 'statements'
  )
  AND (
      (name = 'organisation_id' AND type = 'String')
      OR (name = 'processing_date' AND type = 'Date')
      OR (name = 'updated_at' AND type = 'DateTime64(3)')
  );


-- Verify organisation isolation
SELECT throwIf(
    uniqExact(organisation_id) != 3 OR count() != 3,
    'Silver validation failed: Organisation isolation'
)
FROM silver.accounts
WHERE account_id = 'A001'
  AND processing_date = '2026-12-03';


-- Verify latest duplicate version was selected
SELECT throwIf(
    count() != 1,
    'Silver validation failed: Latest duplicate version not selected'
)
FROM silver.accounts
WHERE organisation_id = 'ORG001'
  AND account_id = 'A001'
  AND processing_date = '2026-12-03'
  AND account_status = 'SUSPENDED';


-- Verify current-state Accounts view
SELECT throwIf(
    count() != 45,
    'Silver validation failed: Incorrect current-state account count'
)
FROM silver.accounts_current;


-- Verify current-state uniqueness
SELECT throwIf(
    count() > 0,
    'Silver validation failed: Duplicate current-state accounts'
)
FROM
(
    SELECT organisation_id, account_id
    FROM silver.accounts_current
    GROUP BY organisation_id, account_id
    HAVING count() > 1
);


-- Verify current-state records use the latest date
SELECT throwIf(
    count() != 45,
    'Silver validation failed: Incorrect current-state processing date'
)
FROM silver.accounts_current
WHERE processing_date = '2026-12-07';