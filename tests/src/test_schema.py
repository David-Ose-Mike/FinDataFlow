import pytest
from src.schema import SCHEMAS


# Test 1: Verify that exactly 10 tables exist
def test_table_count():
    assert len(SCHEMAS) == 10, (
        f"Expected 10 tables, but found {len(SCHEMAS)}"
    )


# Test 2: Verify required columns in every table
@pytest.mark.parametrize("table_name", SCHEMAS.keys())
def test_required_columns(table_name):

    required_columns = {
        "organisation_id",
        "processing_date",
        "source_record_id",
        "updated_at"
    }

    columns = SCHEMAS[table_name]

    missing = required_columns - set(columns)

    assert not missing, (
        f"{table_name} is missing required columns: {missing}"
    )