"""
FinDataFlow - Synthetic Data Schema Definitions

Purpose:
    Define the schemas for 10 financial data tables.

Organisations:
    ORG001, ORG002, ORG003

Processing:
    7 processing dates

Storage:
    Apache ORC files in MinIO

All tables contain:
    organisation_id
    processing_date
    source_record_id
    updated_at
"""

ORGANISATIONS = [
    "ORG001",
    "ORG002",
    "ORG003"
]

START_DATE = "2026-12-01"
NUMBER_OF_DAYS = 7

BUCKET_NAME = "findataflow-bronze"


# --------------------------------------------------
# 1. TABLE SCHEMAS
# --------------------------------------------------

SCHEMAS = {

    "contacts": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "contact_id": "string",
        "first_name": "string",
        "last_name": "string",
        "email": "string",
        "phone": "string",
        "country": "string",
        "customer_type": "string",
        "created_at": "datetime",
        "updated_at": "datetime"
    },

    "advisors": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "advisor_id": "string",
        "first_name": "string",
        "last_name": "string",
        "email": "string",
        "department": "string",
        "advisor_status": "string",
        "hire_date": "date",
        "updated_at": "datetime"
    },

    "securities": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "security_id": "string",
        "security_name": "string",
        "ticker_symbol": "string",
        "security_type": "string",
        "exchange": "string",
        "currency": "string",
        "sector": "string",
        "updated_at": "datetime"
    },

    "accounts": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "account_id": "string",
        "contact_id": "string",
        "advisor_id": "string",
        "account_type": "string",
        "account_status": "string",
        "opening_date": "date",
        "currency": "string",
        "updated_at": "datetime"
    },

    "portfolios": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "portfolio_id": "string",
        "account_id": "string",
        "portfolio_name": "string",
        "portfolio_type": "string",
        "risk_level": "string",
        "base_currency": "string",
        "created_at": "datetime",
        "updated_at": "datetime"
    },

    "transactions": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "transaction_id": "string",
        "account_id": "string",
        "transaction_type": "string",
        "amount": "decimal(18,2)",
        "currency": "string",
        "transaction_date": "date",
        "transaction_status": "string",
        "updated_at": "datetime"
    },

    "holdings": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "holding_id": "string",
        "portfolio_id": "string",
        "security_id": "string",
        "quantity": "decimal(18,4)",
        "average_cost": "decimal(18,4)",
        "market_price": "decimal(18,4)",
        "market_value": "decimal(18,2)",
        "updated_at": "datetime"
    },

    "trades": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "trade_id": "string",
        "portfolio_id": "string",
        "security_id": "string",
        "trade_type": "string",
        "quantity": "decimal(18,4)",
        "price": "decimal(18,4)",
        "trade_amount": "decimal(18,2)",
        "trade_date": "date",
        "trade_status": "string",
        "updated_at": "datetime"
    },

    "fee_schedules": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "fee_schedule_id": "string",
        "portfolio_id": "string",
        "fee_type": "string",
        "fee_percentage": "decimal(8,4)",
        "minimum_fee": "decimal(18,2)",
        "effective_date": "date",
        "expiry_date": "nullable_date",
        "updated_at": "datetime"
    },

    "statements": {
        "organisation_id": "string",
        "processing_date": "date",
        "source_record_id": "string",
        "statement_id": "string",
        "account_id": "string",
        "statement_date": "date",
        "period_start": "date",
        "period_end": "date",
        "opening_balance": "decimal(18,2)",
        "closing_balance": "decimal(18,2)",
        "currency": "string",
        "updated_at": "datetime"
    }
}


# --------------------------------------------------
# 2. BUSINESS KEYS
# --------------------------------------------------

# organisation_id is always included to prevent
# records from different organisations being merged.

BUSINESS_KEYS = {
    "contacts": ["organisation_id", "contact_id"],
    "advisors": ["organisation_id", "advisor_id"],
    "securities": ["organisation_id", "security_id"],
    "accounts": ["organisation_id", "account_id"],
    "portfolios": ["organisation_id", "portfolio_id"],
    "transactions": ["organisation_id", "transaction_id"],
    "holdings": ["organisation_id", "holding_id"],
    "trades": ["organisation_id", "trade_id"],
    "fee_schedules": ["organisation_id", "fee_schedule_id"],
    "statements": ["organisation_id", "statement_id"]
}


# --------------------------------------------------
# 3. FOREIGN KEY RELATIONSHIPS
# --------------------------------------------------

# Format:
# child_table: {
#     child_column: (parent_table, parent_column)
# }

# Every relationship must also match organisation_id.

RELATIONSHIPS = {

    "accounts": {
        "contact_id": ("contacts", "contact_id"),
        "advisor_id": ("advisors", "advisor_id")
    },

    "portfolios": {
        "account_id": ("accounts", "account_id")
    },

    "transactions": {
        "account_id": ("accounts", "account_id")
    },

    "holdings": {
        "portfolio_id": ("portfolios", "portfolio_id"),
        "security_id": ("securities", "security_id")
    },

    "trades": {
        "portfolio_id": ("portfolios", "portfolio_id"),
        "security_id": ("securities", "security_id")
    },

    "fee_schedules": {
        "portfolio_id": ("portfolios", "portfolio_id")
    },

    "statements": {
        "account_id": ("accounts", "account_id")
    }
}


# --------------------------------------------------
# 4. GENERATION ORDER
# --------------------------------------------------

# Parent tables must be generated before child tables.

GENERATION_ORDER = [
    "contacts",
    "advisors",
    "securities",
    "accounts",
    "portfolios",
    "transactions",
    "holdings",
    "trades",
    "fee_schedules",
    "statements"
]
