-- FinDataFlow Bronze Layer
-- Source: MinIO ORC files

CREATE DATABASE IF NOT EXISTS bronze;


-- 1. Contacts
CREATE OR REPLACE VIEW bronze.contacts AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/contacts/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 2. Advisors
CREATE OR REPLACE VIEW bronze.advisors AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/advisors/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 3. Securities
CREATE OR REPLACE VIEW bronze.securities AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/securities/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 4. Accounts
CREATE OR REPLACE VIEW bronze.accounts AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/accounts/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 5. Portfolios
CREATE OR REPLACE VIEW bronze.portfolios AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/portfolios/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 6. Transactions
CREATE OR REPLACE VIEW bronze.transactions AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/transactions/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 7. Holdings
CREATE OR REPLACE VIEW bronze.holdings AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/holdings/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 8. Trades
CREATE OR REPLACE VIEW bronze.trades AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/trades/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 9. Fee Schedules
CREATE OR REPLACE VIEW bronze.fee_schedules AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/fee_schedules/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);


-- 10. Statements
CREATE OR REPLACE VIEW bronze.statements AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/statements/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);
