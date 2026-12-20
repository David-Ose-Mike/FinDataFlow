import os
from datetime import datetime
from pathlib import Path

import sqlparse
import clickhouse_connect

from airflow.sdk import dag, task
from src.main import generate_synthetic_data


BASE_DIR = Path("/opt/airflow")


def get_clickhouse_client():
    return clickhouse_connect.get_client(
        host=os.environ["CLICKHOUSE_HOST"],
        port=int(os.environ["CLICKHOUSE_PORT"]),
        username=os.environ["CLICKHOUSE_USER"],
        password=os.environ["CLICKHOUSE_PASSWORD"]
    )


def execute_sql_file(file_path):
    path = BASE_DIR / file_path

    if not path.is_file():
        raise FileNotFoundError(f"SQL file not found: {path}")

    cleaned_sql = sqlparse.format(
        path.read_text(encoding="utf-8"),
        strip_comments=True
    )

    statements = sqlparse.parse(cleaned_sql)
    client = get_clickhouse_client()

    try:
        for statement in statements:
            sql = str(statement).strip()

            if not sql:
                continue

            if statement.get_type() == "SELECT":
                client.query(sql)
            else:
                client.command(sql)

        print(f"Successfully executed: {file_path}")

    finally:
        client.close()


@dag(
    dag_id="findataflow_pipeline",
    start_date=datetime(2026, 12, 1),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    tags=["findataflow", "bronze", "silver", "gold"]
)
def findataflow_pipeline():

    @task
    def generate_and_upload():
        generate_synthetic_data()

    @task
    def create_bronze():
        execute_sql_file("sql/bronze/bronze_external_tables.sql")

    @task
    def validate_bronze():
        execute_sql_file("tests/bronze/validate_bronze.sql")

    @task
    def create_silver():
        execute_sql_file("sql/silver/create_silver_tables.sql")

    @task
    def transform_silver():
        execute_sql_file("sql/silver/transformations.sql")

    @task
    def validate_silver():
        execute_sql_file("tests/silver/validate_silver.sql")

    @task
    def create_gold():
        execute_sql_file("sql/gold/create_gold_tables.sql")

    @task
    def aggregate_gold():
        execute_sql_file("sql/gold/aggregations.sql")

    @task
    def validate_gold():
        execute_sql_file("tests/gold/validate_gold.sql")

    generation = generate_and_upload()
    bronze = create_bronze()
    bronze_check = validate_bronze()

    silver = create_silver()
    silver_transform = transform_silver()
    silver_check = validate_silver()

    gold = create_gold()
    gold_aggregate = aggregate_gold()
    gold_check = validate_gold()

    (
        generation
        >> bronze
        >> bronze_check
        >> silver
        >> silver_transform
        >> silver_check
        >> gold
        >> gold_aggregate
        >> gold_check
    )


findataflow_pipeline()