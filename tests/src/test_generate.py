import pytest
from datetime import date

from src.generate import generate_organisation
from src.schema import SCHEMAS, ORGANISATIONS


@pytest.fixture
def generated_data():
    return generate_organisation(
        "ORG001",
        date(2026, 12, 1),
        0
    )


def test_all_tables_generated(generated_data):
    assert set(generated_data.keys()) == set(SCHEMAS)


def test_tables_not_empty(generated_data):
    for table_name, records in generated_data.items():
        assert len(records) > 0, f"{table_name} is empty"


def test_organisation_id(generated_data):
    for records in generated_data.values():
        for record in records:
            assert record["organisation_id"] == "ORG001"


def test_processing_date(generated_data):
    for records in generated_data.values():
        for record in records:
            assert record["processing_date"] == date(2026, 12, 1)


def test_generated_columns(generated_data):
    for table_name, records in generated_data.items():
        expected_columns = set(SCHEMAS[table_name])

        for record in records:
            assert set(record) == expected_columns, (
                f"Schema mismatch in {table_name}"
            )


def test_record_counts(generated_data):
    expected_counts = {
        "contacts": 10,
        "advisors": 3,
        "securities": 6,
        "accounts": 15,
        "portfolios": 15,
        "transactions": 30,
        "holdings": 30,
        "trades": 30,
        "fee_schedules": 15,
        "statements": 15
    }

    for table_name, expected in expected_counts.items():
        assert len(generated_data[table_name]) == expected


def test_deliberate_duplicate():
    data = generate_organisation(
        "ORG001",
        date(2026, 12, 3),
        2
    )

    duplicates = [
        row for row in data["accounts"]
        if row["account_id"] == "A001"
    ]

    assert len(duplicates) == 2
    assert duplicates[0]["source_record_id"] != duplicates[1]["source_record_id"]
    assert duplicates[1]["updated_at"] > duplicates[0]["updated_at"]


def test_account_status_change():
    day_one = generate_organisation(
        "ORG001", date(2026, 12, 1), 0
    )

    day_four = generate_organisation(
        "ORG001", date(2026, 12, 4), 3
    )

    def get_status(data):
        return next(
            row["account_status"]
            for row in data["accounts"]
            if row["account_id"] == "A001"
        )

    assert get_status(day_one) == "Active"
    assert get_status(day_four) == "Suspended"


@pytest.mark.parametrize("organisation", ORGANISATIONS)
def test_all_organisations(organisation):
    data = generate_organisation(
        organisation,
        date(2026, 12, 1),
        0
    )

    for records in data.values():
        assert all(
            row["organisation_id"] == organisation
            for row in records
        )