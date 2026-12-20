from io import BytesIO
from unittest.mock import MagicMock, patch

import pytest
import pyarrow as pa
import pyarrow.orc as orc

from src.minio import (
    arrow_type,
    create_arrow_table,
    check_minio,
    get_minio_client,
    upload_records
)
from src.schema import BUCKET_NAME


def test_arrow_type_valid():
    assert arrow_type("string") == pa.string()
    assert arrow_type("date") == pa.date32()
    assert arrow_type("nullable_date") == pa.date32()
    assert arrow_type("datetime") == pa.timestamp("ms")
    assert arrow_type("decimal(18,2)") == pa.decimal128(18, 2)


def test_arrow_type_invalid():
    with pytest.raises(ValueError):
        arrow_type("unknown")


def test_create_arrow_table():
    rows = [
        {"id": "1", "name": "Alice"},
        {"id": "2", "name": "Bob"}
    ]

    schema = {
        "id": "string",
        "name": "string"
    }

    table = create_arrow_table(rows, schema)

    assert table.num_rows == 2
    assert table.column_names == ["id", "name"]


def test_create_arrow_table_missing_field():
    rows = [{"id": "1"}]

    schema = {
        "id": "string",
        "name": "string"
    }

    with pytest.raises((KeyError, ValueError)):
        create_arrow_table(rows, schema)


def test_check_minio_success():
    client = MagicMock()

    assert check_minio(client, retries=1) is True
    client.head_bucket.assert_called_once_with(Bucket=BUCKET_NAME)


def test_check_minio_failure():
    client = MagicMock()
    client.head_bucket.side_effect = Exception("Unavailable")

    assert check_minio(client, retries=1) is False


def test_get_minio_client_missing_config(monkeypatch):
    monkeypatch.delenv("MINIO_ENDPOINT", raising=False)
    monkeypatch.delenv("MINIO_ACCESS_KEY", raising=False)
    monkeypatch.delenv("MINIO_SECRET_KEY", raising=False)

    with pytest.raises(ValueError):
        get_minio_client()


def test_upload_records():
    client = MagicMock()

    rows = [{"id": "1", "name": "Alice"}]
    schema = {"id": "string", "name": "string"}
    object_key = "test/data.orc"

    captured = {}

    def capture_upload(fileobj, bucket, key):
        captured["data"] = fileobj.read()
        captured["bucket"] = bucket
        captured["key"] = key

    client.upload_fileobj.side_effect = capture_upload

    upload_records(client, rows, schema, object_key)

    assert captured["bucket"] == BUCKET_NAME
    assert captured["key"] == object_key

    table = orc.read_table(BytesIO(captured["data"]))

    assert table.num_rows == 1
    assert table.column_names == ["id", "name"]


def test_upload_records_failure():
    client = MagicMock()
    client.upload_fileobj.side_effect = Exception("Upload failed")

    rows = [{"id": "1"}]
    schema = {"id": "string"}

    with pytest.raises(RuntimeError, match="Failed to upload"):
        upload_records(
            client,
            rows,
            schema,
            "test/data.orc"
        )