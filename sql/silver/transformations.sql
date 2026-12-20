-- =====================================================
-- FinDataFlow: SILVER TRANSFORMATIONS
-- =====================================================
-- Source: Bronze views reading ORC files from MinIO
-- Destination: ClickHouse Silver tables
-- Strategy: Full refresh for local development
-- =====================================================


-- =====================================================
-- 1. CONTACTS
-- =====================================================

TRUNCATE TABLE silver.contacts;

INSERT INTO silver.contacts
(
    organisation_id,
    processing_date,
    contact_id,
    first_name,
    last_name,
    email,
    phone,
    country,
    customer_type,
    created_at,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    contact_id,
    first_name,
    last_name,
    email,
    phone,
    country,
    customer_type,
    created_at,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        contact_id,
        first_name,
        last_name,
        email,
        phone,
        country,
        customer_type,
        created_at,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, contact_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(contact_id) AS contact_id,
            trimBoth(first_name) AS first_name,
            trimBoth(last_name) AS last_name,
            lower(trimBoth(email)) AS email,
            trimBoth(phone) AS phone,
            upper(trimBoth(country)) AS country,
            trimBoth(customer_type) AS customer_type,
            CAST(created_at AS DateTime64(3)) AS created_at,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.contacts
    ) AS cleaned
    WHERE organisation_id != '' AND contact_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 2. ADVISORS
-- =====================================================

TRUNCATE TABLE silver.advisors;

INSERT INTO silver.advisors
(
    organisation_id,
    processing_date,
    advisor_id,
    first_name,
    last_name,
    email,
    department,
    advisor_status,
    hire_date,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    advisor_id,
    first_name,
    last_name,
    email,
    department,
    advisor_status,
    hire_date,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        advisor_id,
        first_name,
        last_name,
        email,
        department,
        advisor_status,
        hire_date,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, advisor_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(advisor_id) AS advisor_id,
            trimBoth(first_name) AS first_name,
            trimBoth(last_name) AS last_name,
            lower(trimBoth(email)) AS email,
            trimBoth(department) AS department,
            upper(trimBoth(advisor_status)) AS advisor_status,
            CAST(hire_date AS Date) AS hire_date,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.advisors
    ) AS cleaned
    WHERE organisation_id != '' AND advisor_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 3. SECURITIES
-- =====================================================

TRUNCATE TABLE silver.securities;

INSERT INTO silver.securities
(
    organisation_id,
    processing_date,
    security_id,
    security_name,
    ticker_symbol,
    security_type,
    exchange,
    currency,
    sector,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    security_id,
    security_name,
    ticker_symbol,
    security_type,
    exchange,
    currency,
    sector,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        security_id,
        security_name,
        ticker_symbol,
        security_type,
        exchange,
        currency,
        sector,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, security_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(security_id) AS security_id,
            trimBoth(security_name) AS security_name,
            upper(trimBoth(ticker_symbol)) AS ticker_symbol,
            upper(trimBoth(security_type)) AS security_type,
            upper(trimBoth(exchange)) AS exchange,
            upper(trimBoth(currency)) AS currency,
            trimBoth(sector) AS sector,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.securities
    ) AS cleaned
    WHERE organisation_id != '' AND security_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 4. ACCOUNTS
-- =====================================================

TRUNCATE TABLE silver.accounts;

INSERT INTO silver.accounts
(
    organisation_id,
    processing_date,
    account_id,
    contact_id,
    advisor_id,
    account_type,
    account_status,
    opening_date,
    currency,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    account_id,
    contact_id,
    advisor_id,
    account_type,
    account_status,
    opening_date,
    currency,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        account_id,
        contact_id,
        advisor_id,
        account_type,
        account_status,
        opening_date,
        currency,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, account_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(account_id) AS account_id,
            trimBoth(contact_id) AS contact_id,
            trimBoth(advisor_id) AS advisor_id,
            trimBoth(account_type) AS account_type,
            upper(trimBoth(account_status)) AS account_status,
            CAST(opening_date AS Date) AS opening_date,
            upper(trimBoth(currency)) AS currency,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.accounts
    ) AS cleaned
    WHERE organisation_id != '' AND account_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 5. PORTFOLIOS
-- =====================================================

TRUNCATE TABLE silver.portfolios;

INSERT INTO silver.portfolios
(
    organisation_id,
    processing_date,
    portfolio_id,
    account_id,
    portfolio_name,
    portfolio_type,
    risk_level,
    base_currency,
    created_at,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    portfolio_id,
    account_id,
    portfolio_name,
    portfolio_type,
    risk_level,
    base_currency,
    created_at,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        portfolio_id,
        account_id,
        portfolio_name,
        portfolio_type,
        risk_level,
        base_currency,
        created_at,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, portfolio_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(portfolio_id) AS portfolio_id,
            trimBoth(account_id) AS account_id,
            trimBoth(portfolio_name) AS portfolio_name,
            trimBoth(portfolio_type) AS portfolio_type,
            upper(trimBoth(risk_level)) AS risk_level,
            upper(trimBoth(base_currency)) AS base_currency,
            CAST(created_at AS DateTime64(3)) AS created_at,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.portfolios
    ) AS cleaned
    WHERE organisation_id != '' AND portfolio_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 6. TRANSACTIONS
-- =====================================================

TRUNCATE TABLE silver.transactions;

INSERT INTO silver.transactions
(
    organisation_id,
    processing_date,
    transaction_id,
    account_id,
    transaction_type,
    amount,
    currency,
    transaction_date,
    transaction_status,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    transaction_id,
    account_id,
    transaction_type,
    amount,
    currency,
    transaction_date,
    transaction_status,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        transaction_id,
        account_id,
        transaction_type,
        amount,
        currency,
        transaction_date,
        transaction_status,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, transaction_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(transaction_id) AS transaction_id,
            trimBoth(account_id) AS account_id,
            upper(trimBoth(transaction_type)) AS transaction_type,
            CAST(amount AS Decimal(18,2)) AS amount,
            upper(trimBoth(currency)) AS currency,
            CAST(transaction_date AS Date) AS transaction_date,
            upper(trimBoth(transaction_status)) AS transaction_status,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.transactions
    ) AS cleaned
    WHERE organisation_id != '' AND transaction_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 7. HOLDINGS
-- =====================================================

TRUNCATE TABLE silver.holdings;

INSERT INTO silver.holdings
(
    organisation_id,
    processing_date,
    holding_id,
    portfolio_id,
    security_id,
    quantity,
    average_cost,
    market_price,
    market_value,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    holding_id,
    portfolio_id,
    security_id,
    quantity,
    average_cost,
    market_price,
    market_value,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        holding_id,
        portfolio_id,
        security_id,
        quantity,
        average_cost,
        market_price,
        market_value,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, holding_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(holding_id) AS holding_id,
            trimBoth(portfolio_id) AS portfolio_id,
            trimBoth(security_id) AS security_id,
            CAST(quantity AS Decimal(18,4)) AS quantity,
            CAST(average_cost AS Decimal(18,4)) AS average_cost,
            CAST(market_price AS Decimal(18,4)) AS market_price,
            CAST(market_value AS Decimal(18,2)) AS market_value,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.holdings
    ) AS cleaned
    WHERE organisation_id != '' AND holding_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 8. TRADES
-- =====================================================

TRUNCATE TABLE silver.trades;

INSERT INTO silver.trades
(
    organisation_id,
    processing_date,
    trade_id,
    portfolio_id,
    security_id,
    trade_type,
    quantity,
    price,
    trade_amount,
    trade_date,
    trade_status,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    trade_id,
    portfolio_id,
    security_id,
    trade_type,
    quantity,
    price,
    trade_amount,
    trade_date,
    trade_status,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        trade_id,
        portfolio_id,
        security_id,
        trade_type,
        quantity,
        price,
        trade_amount,
        trade_date,
        trade_status,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, trade_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(trade_id) AS trade_id,
            trimBoth(portfolio_id) AS portfolio_id,
            trimBoth(security_id) AS security_id,
            upper(trimBoth(trade_type)) AS trade_type,
            CAST(quantity AS Decimal(18,4)) AS quantity,
            CAST(price AS Decimal(18,4)) AS price,
            CAST(trade_amount AS Decimal(18,2)) AS trade_amount,
            CAST(trade_date AS Date) AS trade_date,
            upper(trimBoth(trade_status)) AS trade_status,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.trades
    ) AS cleaned
    WHERE organisation_id != '' AND trade_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 9. FEE SCHEDULES
-- =====================================================

TRUNCATE TABLE silver.fee_schedules;

INSERT INTO silver.fee_schedules
(
    organisation_id,
    processing_date,
    fee_schedule_id,
    portfolio_id,
    fee_type,
    fee_percentage,
    minimum_fee,
    effective_date,
    expiry_date,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    fee_schedule_id,
    portfolio_id,
    fee_type,
    fee_percentage,
    minimum_fee,
    effective_date,
    expiry_date,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        fee_schedule_id,
        portfolio_id,
        fee_type,
        fee_percentage,
        minimum_fee,
        effective_date,
        expiry_date,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, fee_schedule_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(fee_schedule_id) AS fee_schedule_id,
            trimBoth(portfolio_id) AS portfolio_id,
            upper(trimBoth(fee_type)) AS fee_type,
            CAST(fee_percentage AS Decimal(8,4)) AS fee_percentage,
            CAST(minimum_fee AS Decimal(18,2)) AS minimum_fee,
            CAST(effective_date AS Date) AS effective_date,
            CAST(expiry_date AS Nullable(Date)) AS expiry_date,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.fee_schedules
    ) AS cleaned
    WHERE organisation_id != '' AND fee_schedule_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- 10. STATEMENTS
-- =====================================================

TRUNCATE TABLE silver.statements;

INSERT INTO silver.statements
(
    organisation_id,
    processing_date,
    statement_id,
    account_id,
    statement_date,
    period_start,
    period_end,
    opening_balance,
    closing_balance,
    currency,
    updated_at
)
SELECT
    organisation_id,
    processing_date,
    statement_id,
    account_id,
    statement_date,
    period_start,
    period_end,
    opening_balance,
    closing_balance,
    currency,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        statement_id,
        account_id,
        statement_date,
        period_start,
        period_end,
        opening_balance,
        closing_balance,
        currency,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, processing_date, statement_id
            ORDER BY updated_at DESC, source_record_id DESC
        ) AS row_num
    FROM
    (
        SELECT
            trimBoth(organisation_id) AS organisation_id,
            CAST(processing_date AS Date) AS processing_date,
            trimBoth(statement_id) AS statement_id,
            trimBoth(account_id) AS account_id,
            CAST(statement_date AS Date) AS statement_date,
            CAST(period_start AS Date) AS period_start,
            CAST(period_end AS Date) AS period_end,
            CAST(opening_balance AS Decimal(18,2)) AS opening_balance,
            CAST(closing_balance AS Decimal(18,2)) AS closing_balance,
            upper(trimBoth(currency)) AS currency,
            CAST(updated_at AS DateTime64(3)) AS updated_at,
            source_record_id
        FROM bronze.statements
    ) AS cleaned
    WHERE organisation_id != '' AND statement_id != ''
) AS ranked
WHERE row_num = 1;


-- =====================================================
-- CURRENT-STATE VIEWS
-- =====================================================
-- These views select the latest daily record for each
-- organisation and business key.
-- Historical records remain in the Silver tables.


-- 1. CONTACTS CURRENT

CREATE OR REPLACE VIEW silver.contacts_current AS
SELECT
    organisation_id,
    processing_date,
    contact_id,
    first_name,
    last_name,
    email,
    phone,
    country,
    customer_type,
    created_at,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        contact_id,
        first_name,
        last_name,
        email,
        phone,
        country,
        customer_type,
        created_at,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, contact_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.contacts
)
WHERE current_rank = 1;


-- 2. ADVISORS CURRENT

CREATE OR REPLACE VIEW silver.advisors_current AS
SELECT
    organisation_id,
    processing_date,
    advisor_id,
    first_name,
    last_name,
    email,
    department,
    advisor_status,
    hire_date,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        advisor_id,
        first_name,
        last_name,
        email,
        department,
        advisor_status,
        hire_date,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, advisor_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.advisors
)
WHERE current_rank = 1;


-- 3. SECURITIES CURRENT

CREATE OR REPLACE VIEW silver.securities_current AS
SELECT
    organisation_id,
    processing_date,
    security_id,
    security_name,
    ticker_symbol,
    security_type,
    exchange,
    currency,
    sector,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        security_id,
        security_name,
        ticker_symbol,
        security_type,
        exchange,
        currency,
        sector,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, security_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.securities
)
WHERE current_rank = 1;


-- 4. ACCOUNTS CURRENT

CREATE OR REPLACE VIEW silver.accounts_current AS
SELECT
    organisation_id,
    processing_date,
    account_id,
    contact_id,
    advisor_id,
    account_type,
    account_status,
    opening_date,
    currency,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        account_id,
        contact_id,
        advisor_id,
        account_type,
        account_status,
        opening_date,
        currency,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, account_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.accounts
)
WHERE current_rank = 1;


-- 5. PORTFOLIOS CURRENT

CREATE OR REPLACE VIEW silver.portfolios_current AS
SELECT
    organisation_id,
    processing_date,
    portfolio_id,
    account_id,
    portfolio_name,
    portfolio_type,
    risk_level,
    base_currency,
    created_at,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        portfolio_id,
        account_id,
        portfolio_name,
        portfolio_type,
        risk_level,
        base_currency,
        created_at,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, portfolio_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.portfolios
)
WHERE current_rank = 1;


-- 6. TRANSACTIONS CURRENT

CREATE OR REPLACE VIEW silver.transactions_current AS
SELECT
    organisation_id,
    processing_date,
    transaction_id,
    account_id,
    transaction_type,
    amount,
    currency,
    transaction_date,
    transaction_status,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        transaction_id,
        account_id,
        transaction_type,
        amount,
        currency,
        transaction_date,
        transaction_status,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, transaction_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.transactions
)
WHERE current_rank = 1;


-- 7. HOLDINGS CURRENT

CREATE OR REPLACE VIEW silver.holdings_current AS
SELECT
    organisation_id,
    processing_date,
    holding_id,
    portfolio_id,
    security_id,
    quantity,
    average_cost,
    market_price,
    market_value,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        holding_id,
        portfolio_id,
        security_id,
        quantity,
        average_cost,
        market_price,
        market_value,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, holding_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.holdings
)
WHERE current_rank = 1;


-- 8. TRADES CURRENT

CREATE OR REPLACE VIEW silver.trades_current AS
SELECT
    organisation_id,
    processing_date,
    trade_id,
    portfolio_id,
    security_id,
    trade_type,
    quantity,
    price,
    trade_amount,
    trade_date,
    trade_status,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        trade_id,
        portfolio_id,
        security_id,
        trade_type,
        quantity,
        price,
        trade_amount,
        trade_date,
        trade_status,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, trade_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.trades
)
WHERE current_rank = 1;


-- 9. FEE SCHEDULES CURRENT

CREATE OR REPLACE VIEW silver.fee_schedules_current AS
SELECT
    organisation_id,
    processing_date,
    fee_schedule_id,
    portfolio_id,
    fee_type,
    fee_percentage,
    minimum_fee,
    effective_date,
    expiry_date,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        fee_schedule_id,
        portfolio_id,
        fee_type,
        fee_percentage,
        minimum_fee,
        effective_date,
        expiry_date,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, fee_schedule_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.fee_schedules
)
WHERE current_rank = 1;


-- 10. STATEMENTS CURRENT

CREATE OR REPLACE VIEW silver.statements_current AS
SELECT
    organisation_id,
    processing_date,
    statement_id,
    account_id,
    statement_date,
    period_start,
    period_end,
    opening_balance,
    closing_balance,
    currency,
    updated_at
FROM
(
    SELECT
        organisation_id,
        processing_date,
        statement_id,
        account_id,
        statement_date,
        period_start,
        period_end,
        opening_balance,
        closing_balance,
        currency,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY organisation_id, statement_id
            ORDER BY processing_date DESC, updated_at DESC
        ) AS current_rank
    FROM silver.statements
)
WHERE current_rank = 1;