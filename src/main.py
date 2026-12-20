from datetime import date, timedelta

from .schema import (
    ORGANISATIONS,
    START_DATE,
    NUMBER_OF_DAYS,
    BUCKET_NAME,
    SCHEMAS
)

from .generate import generate_organisation
from .minio import get_minio_client, upload_records


def generate_synthetic_data():
    client = get_minio_client()
    start = date.fromisoformat(START_DATE)
    count = 0

    for day_index in range(NUMBER_OF_DAYS):
        day = start + timedelta(days=day_index)

        for org in ORGANISATIONS:
            tables = generate_organisation(org, day, day_index)

            for table_name, rows in tables.items():
                object_key = (
                    f"{table_name}/"
                    f"organisation_id={org}/"
                    f"processing_date={day.isoformat()}/"
                    f"data.orc"
                )

                upload_records(
                    client,
                    rows,
                    SCHEMAS[table_name],
                    object_key
                )

                count += 1

    print(f"Successfully uploaded {count} ORC files to {BUCKET_NAME}")


if __name__ == "__main__":
    generate_synthetic_data()