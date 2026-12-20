import os
import time
from io import BytesIO

import boto3
import pyarrow as pa
import pyarrow.orc as orc

from .schema import BUCKET_NAME


def arrow_type(dtype):
    types = {
        "string": pa.string(),
        "date": pa.date32(),
        "nullable_date": pa.date32(),
        "datetime": pa.timestamp("ms"),
    }

    if dtype in types:
        return types[dtype]

    if dtype.startswith("decimal(") and dtype.endswith(")"):
        precision, scale = map(int, dtype[8:-1].split(","))
        return pa.decimal128(precision, scale)

    raise ValueError(f"Unsupported data type: {dtype}")


def create_arrow_table(rows, schema):
    fields = [
        pa.field(
            name,
            arrow_type(dtype),
            nullable=dtype == "nullable_date"
        )
        for name, dtype in schema.items()
    ]

    columns = {
        name: [row[name] for row in rows]
        for name in schema
    }

    return pa.Table.from_pydict(
        columns,
        schema=pa.schema(fields)
    )


def check_minio(client, retries: int = 10) -> bool:
    for attempt in range(1, retries + 1):
        try:
            client.head_bucket(Bucket=BUCKET_NAME)
            return True
        except Exception as error:
            print(f"Attempt {attempt}/{retries}: {error}")

            if attempt < retries:
                time.sleep(3)

    return False


def get_minio_client():
    endpoint = os.getenv("MINIO_ENDPOINT")
    access_key = os.getenv("MINIO_ACCESS_KEY")
    secret_key = os.getenv("MINIO_SECRET_KEY")

    if not all([endpoint, access_key, secret_key]):
        raise ValueError("MinIO configuration is missing")

    client = boto3.client(
        "s3",
        endpoint_url=endpoint,
        aws_access_key_id=access_key,
        aws_secret_access_key=secret_key,
        region_name="us-east-1"
    )

    if not check_minio(client):
        raise RuntimeError("MinIO bucket is unavailable")

    return client


def upload_records(client, rows, schema, object_key):
    table = create_arrow_table(rows, schema)

    try:
        with BytesIO() as buffer:
            orc.write_table(table, buffer)
            buffer.seek(0)

            client.upload_fileobj(
                buffer,
                BUCKET_NAME,
                object_key
            )

    except Exception as error:
        raise RuntimeError(
            f"Failed to upload {object_key}: {error}"
        ) from error