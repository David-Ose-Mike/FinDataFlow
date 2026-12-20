"""
FinDataFlow - Synthetic Financial Data Generator

Generates synthetic financial records for 10 tables.
ORC export, MinIO upload, and orchestration are handled separately.
"""

from datetime import date, datetime, timedelta
from decimal import Decimal

from .schema import SCHEMAS


def money(value, scale=2):
    return Decimal(str(value)).quantize(
        Decimal("1").scaleb(-scale)
    )


def generate_organisation(org, day, day_index):
    timestamp = datetime.combine(day, datetime.min.time()).replace(hour=12)
    created = datetime(2026, 1, 1, 9)

    tables = {name: [] for name in SCHEMAS}

    def add(name, business_id, **fields):
        row = {
            "organisation_id": org,
            "processing_date": day,
            "source_record_id": (
                f"{org}-{day.isoformat()}-{name}-{business_id}-v1"
            ),
            "updated_at": timestamp,
            **fields
        }

        tables[name].append(row)
        return row

    # 1. CONTACTS
    for i in range(1, 11):
        add(
            "contacts",
            f"C{i:03}",
            contact_id=f"C{i:03}",
            first_name=f"First{i}",
            last_name=f"Last{i}",
            email=f"{org.lower()}.customer{i}@example.test",
            phone=f"+1555000{i:04}",
            country="US",
            customer_type="Individual",
            created_at=created
        )

    # 2. ADVISORS
    for i in range(1, 4):
        add(
            "advisors",
            f"ADV{i:03}",
            advisor_id=f"ADV{i:03}",
            first_name=f"Advisor{i}",
            last_name="Demo",
            email=f"{org.lower()}.advisor{i}@example.test",
            department="Wealth Management",
            advisor_status="Active",
            hire_date=date(2025, 1, 1)
        )

    # 3. SECURITIES
    for i in range(1, 7):
        add(
            "securities",
            f"S{i:03}",
            security_id=f"S{i:03}",
            security_name=f"Synthetic Security {i}",
            ticker_symbol=f"TEST{i}",
            security_type="ETF",
            exchange="TEST_EXCHANGE",
            currency="USD",
            sector="Diversified"
        )

    # 4. ACCOUNTS, PORTFOLIOS, FEES, STATEMENTS
    for i in range(1, 16):
        account_id = f"A{i:03}"
        portfolio_id = f"P{i:03}"

        contact_id = f"C{((i - 1) % 10) + 1:03}"
        advisor_id = f"ADV{((i - 1) % 3) + 1:03}"

        add(
            "accounts",
            account_id,
            account_id=account_id,
            contact_id=contact_id,
            advisor_id=advisor_id,
            account_type="Investment",
            account_status=(
                "Suspended" if i == 1 and day_index >= 3 else "Active"
            ),
            opening_date=date(2025, 6, 1),
            currency="USD"
        )

        add(
            "portfolios",
            portfolio_id,
            portfolio_id=portfolio_id,
            account_id=account_id,
            portfolio_name=f"Portfolio {i}",
            portfolio_type="Balanced",
            risk_level="Medium",
            base_currency="USD",
            created_at=created
        )

        add(
            "fee_schedules",
            f"F{i:03}",
            fee_schedule_id=f"F{i:03}",
            portfolio_id=portfolio_id,
            fee_type="Management",
            fee_percentage=money("1.5000", 4),
            minimum_fee=money(25),
            effective_date=date(2025, 1, 1),
            expiry_date=None
        )

        add(
            "statements",
            f"ST{i:03}",
            statement_id=f"ST{i:03}",
            account_id=account_id,
            statement_date=day,
            period_start=day,
            period_end=day,
            opening_balance=money(1000 + i * 10),
            closing_balance=money(1000 + i * 10 + day_index * 5),
            currency="USD"
        )

    # 5. TRANSACTIONS, TRADES, HOLDINGS
    for i in range(1, 31):
        account_id = f"A{((i - 1) % 15) + 1:03}"
        portfolio_id = f"P{((i - 1) % 15) + 1:03}"
        security_id = f"S{((i - 1) % 6) + 1:03}"

        add(
            "transactions",
            f"T{i:03}",
            transaction_id=f"T{i:03}",
            account_id=account_id,
            transaction_type="Deposit",
            amount=money(100 + i + day_index),
            currency="USD",
            transaction_date=day,
            transaction_status="Completed"
        )

        add(
            "trades",
            f"TR{i:03}",
            trade_id=f"TR{i:03}",
            portfolio_id=portfolio_id,
            security_id=security_id,
            trade_type="Buy",
            quantity=money("2.0000", 4),
            price=money(50 + i, 4),
            trade_amount=money(2 * (50 + i)),
            trade_date=day,
            trade_status="Executed"
        )

        add(
            "holdings",
            f"H{i:03}",
            holding_id=f"H{i:03}",
            portfolio_id=portfolio_id,
            security_id=security_id,
            quantity=money("2.0000", 4),
            average_cost=money(40 + i, 4),
            market_price=money(50 + i + day_index, 4),
            market_value=money(2 * (50 + i + day_index))
        )

    # 6. DELIBERATE DUPLICATE FOR SILVER DEDUPLICATION
    if org == "ORG001" and day_index == 2:
        original = next(
            row for row in tables["accounts"]
            if row["account_id"] == "A001"
        )

        newer = original.copy()
        newer["source_record_id"] = (
            newer["source_record_id"].replace("-v1", "-v2")
        )
        newer["updated_at"] = timestamp + timedelta(minutes=1)
        newer["account_status"] = "Suspended"

        tables["accounts"].append(newer)

    return tables