-- FinDataFlow Bronze Validation

-- Verify all 10 Bronze views exist
SELECT throwIf(
    count() != 10,
    'Bronze validation failed: Expected 10 views'
)
FROM system.tables
WHERE database = 'bronze'
  AND engine = 'View';


-- Verify expected record counts
SELECT throwIf(
    countIf(actual_rows != expected_rows) > 0,
    'Bronze validation failed: Unexpected record counts'
)
FROM
(
    SELECT 'accounts' AS table_name, count() AS actual_rows, 316 AS expected_rows
    FROM bronze.accounts

    UNION ALL
    SELECT 'contacts', count(), 210
    FROM bronze.contacts

    UNION ALL
    SELECT 'advisors', count(), 63
    FROM bronze.advisors

    UNION ALL
    SELECT 'securities', count(), 126
    FROM bronze.securities

    UNION ALL
    SELECT 'portfolios', count(), 315
    FROM bronze.portfolios

    UNION ALL
    SELECT 'transactions', count(), 630
    FROM bronze.transactions

    UNION ALL
    SELECT 'holdings', count(), 630
    FROM bronze.holdings

    UNION ALL
    SELECT 'trades', count(), 630
    FROM bronze.trades

    UNION ALL
    SELECT 'fee_schedules', count(), 315
    FROM bronze.fee_schedules

    UNION ALL
    SELECT 'statements', count(), 315
    FROM bronze.statements
);


-- Verify mandatory partition values across all 10 tables
SELECT throwIf(
    sum(invalid_rows) > 0,
    'Bronze validation failed: Missing organisation_id or processing_date'
)
FROM
(
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01')) AS invalid_rows
    FROM bronze.accounts

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.contacts

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.advisors

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.securities

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.portfolios

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.transactions

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.holdings

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.trades

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.fee_schedules

    UNION ALL
    SELECT countIf(organisation_id = '' OR processing_date = toDate('1970-01-01'))
    FROM bronze.statements
);


-- Verify three organisations and seven dates
SELECT throwIf(
    uniqExact(organisation_id) != 3
    OR uniqExact(processing_date) != 7,
    'Bronze validation failed: Incorrect organisation or date coverage'
)
FROM bronze.accounts;


-- Verify the deliberately seeded duplicate exists
SELECT throwIf(
    count() != 2,
    'Bronze validation failed: Seeded duplicate not found'
)
FROM bronze.accounts
WHERE organisation_id = 'ORG001'
  AND account_id = 'A001'
  AND processing_date = '2026-12-03';