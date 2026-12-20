# FinDataFlow

### End-to-End Financial Data Engineering Pipeline

**FinDataFlow** is a containerized financial data engineering project that demonstrates the design and implementation of an end-to-end ETL pipeline using Python, MinIO, ClickHouse, Apache Airflow, and Docker.

The project generates synthetic financial datasets, stores them in Apache ORC format, processes them through a Medallion Architecture (Bronze, Silver, and Gold), and produces validated, analytics-ready financial metrics.

Apache Airflow orchestrates the pipeline, ensuring that each processing stage completes successfully before downstream tasks execute.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Key Features](#key-features)
3. [Technology Stack](#technology-stack)
4. [System Architecture](#system-architecture)
5. [Data Model](#data-model)
6. [Medallion Architecture](#medallion-architecture)
7. [Apache Airflow Orchestration](#apache-airflow-orchestration)
8. [Project Structure](#project-structure)
9. [Getting Started](#getting-started)
10. [Environment Configuration](#environment-configuration)
11. [Running the Pipeline](#running-the-pipeline)
12. [Data Quality and Validation](#data-quality-and-validation)
13. [Pipeline Execution Results](#pipeline-execution-results)
14. [Project Screenshots](#project-screenshots)
15. [Failure Handling](#failure-handling)
16. [Optional Scheduling](#optional-scheduling)
17. [Troubleshooting](#troubleshooting)
18. [Design Considerations](#design-considerations)

---

## Project Overview

Financial institutions generate large volumes of data across accounts, portfolios, transactions, securities, advisors, and other operational systems.

Before this information can support reporting and analytics, it must be collected, standardized, validated, and transformed into reliable datasets.

FinDataFlow demonstrates how these operations can be implemented using an open-source data engineering stack.

The pipeline follows six major stages:

1. Generate synthetic financial records using Python.
2. Store generated datasets as Apache ORC files in MinIO.
3. Expose source data through ClickHouse Bronze views.
4. Clean, standardize, and deduplicate records in Silver.
5. Produce financial aggregations in Gold.
6. Validate each processing layer using automated SQL assertions.

Apache Airflow coordinates these operations through a dependency-driven workflow.

### Project Objectives

- Build a reproducible financial data engineering pipeline.
- Implement Bronze, Silver, and Gold data processing layers.
- Use S3-compatible object storage for source datasets.
- Apply data cleaning and deduplication techniques.
- Preserve historical records while exposing current-state data.
- Generate financial metrics suitable for analytical queries.
- Implement automated data quality checks.
- Orchestrate pipeline execution using Apache Airflow.
- Containerize the application using Docker Compose.

---

## Key Features

### Synthetic Financial Data Generation

Generates structured financial records across 10 related entities.

### Multi-Organisation Data Processing

Supports three independent organisations:

- ORG001
- ORG002
- ORG003

Organisation identifiers are included in business keys and relationship definitions to maintain data isolation.

### Partitioned Object Storage

Stores financial records in MinIO using Apache ORC files partitioned by:

- Entity
- Organisation
- Processing date

### Medallion Architecture

Implements three processing layers:

- Bronze: Source data access
- Silver: Cleaned and deduplicated records
- Gold: Analytical aggregations

### Historical and Current-State Data

Preserves daily records while providing views representing the latest available state of each entity.

### Automated Data Quality Validation

Uses ClickHouse SQL assertions to verify data integrity, record counts, uniqueness, and aggregation accuracy.

### Workflow Orchestration

Uses Apache Airflow to execute nine sequential tasks with dependency-based failure handling.

### Containerized Infrastructure

Runs application services through Docker Compose.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.11 | Synthetic data generation and ingestion |
| Apache ORC | Columnar source data storage |
| MinIO | S3-compatible object storage |
| ClickHouse | Data processing and analytical database |
| Apache Airflow 3.1.5 | Pipeline orchestration |
| PostgreSQL 16 | Airflow metadata database |
| Docker | Containerization |
| Docker Compose | Multi-container deployment |
| SQL | Transformations, aggregations, and validation |
| Pytest | Python unit testing |

---

## System Architecture

FinDataFlow separates data storage, processing, orchestration, and validation responsibilities.

### High-Level Architecture

```mermaid
flowchart TB

    subgraph Generation["DATA GENERATION"]
        Python["Python Synthetic Data Generator"]
    end

    subgraph Storage["OBJECT STORAGE"]
        MinIO[("MinIO - Apache ORC Files")]
    end

    subgraph Processing["CLICKHOUSE DATA PROCESSING"]
        Bronze["BRONZE - 10 Source Views"]
        BronzeCheck{"Bronze Validation"}

        Silver["SILVER - 10 MergeTree Tables"]
        Current["10 Current-State Views"]
        SilverCheck{"Silver Validation"}

        Gold["GOLD - 3 Analytical Tables"]
        GoldCheck{"Gold Validation"}
    end

    subgraph Orchestration["APACHE AIRFLOW"]
        Scheduler["Airflow Scheduler"]
        Processor["DAG Processor"]
        API["Airflow API Server / UI"]
        PostgreSQL[("PostgreSQL Metadata")]
    end

    Python -->|"Generate and Upload ORC"| MinIO

    MinIO -->|"ClickHouse s3() Reads"| Bronze

    Bronze --> BronzeCheck
    BronzeCheck --> Silver

    Silver --> Current
    Silver --> SilverCheck

    SilverCheck --> Gold
    Gold --> GoldCheck

    Scheduler -.->|"Orchestrates Pipeline"| Python
    Scheduler -.->|"Coordinates SQL Tasks"| Bronze
    Scheduler -.->|"Coordinates SQL Tasks"| Silver
    Scheduler -.->|"Coordinates SQL Tasks"| Gold

    Scheduler --- PostgreSQL
    API --- PostgreSQL
    Processor --- PostgreSQL
```

### Architecture Components

**Python Data Generator**

Creates synthetic financial records using predefined schemas, organisation identifiers, business relationships, and processing dates.

**MinIO Object Storage**

Stores generated ORC files in a partitioned directory structure.

**ClickHouse Bronze Layer**

Provides views that read source data directly from MinIO using the ClickHouse `s3()` table function.

**ClickHouse Silver Layer**

Stores cleaned, standardized, and deduplicated financial records in MergeTree tables.

**ClickHouse Gold Layer**

Generates daily financial metrics from Silver data.

**Apache Airflow**

Coordinates generation, ingestion, transformation, aggregation, and validation.

**PostgreSQL**

Stores Airflow metadata, including DAG execution information and task states.

**Docker Compose**

Provides the local containerized infrastructure.

---

## Data Model

The synthetic dataset contains 10 financial entities.

| Entity | Description |
|---|---|
| Contacts | Customer information |
| Advisors | Financial advisor information |
| Securities | Financial instruments |
| Accounts | Customer financial accounts |
| Portfolios | Investment portfolios |
| Transactions | Financial account transactions |
| Holdings | Portfolio asset holdings |
| Trades | Security trading activities |
| Fee Schedules | Portfolio fee configurations |
| Statements | Financial account statements |

### Data Generation Configuration

| Parameter | Value |
|---|---|
| Organisations | 3 |
| Processing dates | 7 |
| Start date | 2026-12-01 |
| End date | 2026-12-07 |
| Financial entities | 10 |
| Storage format | Apache ORC |
| Storage bucket | findataflow-bronze |
| Expected ORC files | 210 |

The expected number of generated files is:

**10 entities × 3 organisations × 7 processing dates = 210 ORC files**

### Business Keys

Every entity uses an organisation-specific business key.

For example:

- Contacts: `organisation_id`, `contact_id`
- Accounts: `organisation_id`, `account_id`
- Portfolios: `organisation_id`, `portfolio_id`
- Transactions: `organisation_id`, `transaction_id`

This prevents records belonging to different organisations from being incorrectly merged.

### Entity Relationships

```mermaid
flowchart TD

    Contacts["Contacts"]
    Advisors["Advisors"]
    Accounts["Accounts"]
    Portfolios["Portfolios"]
    Transactions["Transactions"]
    Holdings["Holdings"]
    Trades["Trades"]
    Securities["Securities"]
    Fees["Fee Schedules"]
    Statements["Statements"]

    Contacts --> Accounts
    Advisors --> Accounts

    Accounts --> Portfolios
    Accounts --> Transactions
    Accounts --> Statements

    Portfolios --> Holdings
    Portfolios --> Trades
    Portfolios --> Fees

    Securities --> Holdings
    Securities --> Trades
```

All defined relationships also require matching organisation identifiers.

---

## Medallion Architecture

FinDataFlow uses a three-layer data processing architecture.

### Bronze Layer

The Bronze layer provides access to raw financial datasets stored in MinIO.

Generated files follow this partitioning structure:

```text
findataflow-bronze/
    accounts/
        organisation_id=ORG001/
            processing_date=2026-12-01/
                data.orc
```

ClickHouse creates 10 Bronze views that read the ORC files directly.

Example:

```sql
CREATE OR REPLACE VIEW bronze.accounts AS
SELECT *
FROM s3(
    minio_config,
    url = 'http://minio:9000/findataflow-bronze/accounts/organisation_id=*/processing_date=*/data.orc',
    format = 'ORC'
);
```

The ## Data Cleaning

Silver transformations perform:

- Whitespace removal
- Email normalization
- Uppercase standardization for selected fields
- Date and timestamp conversion
- Decimal type conversion
- Mandatory identifier filtering

#### Deduplication

Records are deduplicated using ClickHouse window functions.

Example:

```sql
ROW_NUMBER() OVER (
    PARTITION BY
        organisation_id,
        processing_date,
        account_id
    ORDER BY
        updated_at DESC,
        source_record_id DESC
)
```

This retains the latest version of each business record within its organisation and processing date.

#### Historical Records

Silver tables preserve records across the seven processing dates.

For example:

`silver.accounts`

Contains the historical account records.

#### Current-State Views

Current-state views select the latest available record for each organisation and business key.

Example:

`silver.accounts_current`

The current-state view uses the latest processing date and update timestamp.

For the configured dataset:

| Dataset | Expected records |
|---|---:|
| silver.accounts | 315 |
| silver.accounts_current | 45 |

#### Full-Refresh Strategy

Silver transformations use:

1. `TRUNCATE TABLE`
2. `INSERT INTO ... SELECT`

This approach is suitable for the project's relatively small and reproducible dataset.

**Silver SQL files:**

- `sql/silver/create_silver_tables.sql`
- `sql/silver/transformations.sql`

### Gold Layer

The Gold layer transforms cleaned Silver records into analytical metrics.

Three aggregation tables are created.

#### Daily Transaction Metrics

Table:

`gold.daily_transaction_metrics`

Metrics include:

- Transaction count
- Total transaction amount
- Completed transactions
- Pending transactions
- Failed transactions

#### Daily Account Metrics

Table:

`gold.daily_account_metrics`

Metrics include:

- Total accounts
- Active accounts
- Suspended accounts
- Closed accounts

#### Daily Portfolio Metrics

Table:

`gold.daily_portfolio_metrics`

Metrics include:

- Total holdings
- Total quantity
- Total market value

### Expected Gold Records

| Gold Table | Expected Records |
|---|---:|
| daily_transaction_metrics | 21 |
| daily_account_metrics | 21 |
| daily_portfolio_metrics | 315 |
| **Total** | **357** |

These record counts apply to the configured synthetic dataset.

**Gold SQL files:**

- `sql/gold/create_gold_tables.sql`
- `sql/gold/aggregations.sql`

---

## Apache Airflow Orchestration

Apache Airflow coordinates the complete pipeline.

The DAG is defined in:

`dags/findataflow_pipeline.py`

### DAG Configuration

| Setting | Value |
|---|---|
| DAG ID | findataflow_pipeline |
| Start date | 2026-12-01 |
| Schedule | None |
| Catchup | False |
| Maximum active runs | 1 |
| Executor | LocalExecutor |

The pipeline is triggered manually by default.

### Pipeline Execution Flow

```mermaid
flowchart TD

    A["generate_and_upload"]
    B["create_bronze"]
    C["validate_bronze"]
    D["create_silver"]
    E["transform_silver"]
    F["validate_silver"]
    G["create_gold"]
    H["aggregate_gold"]
    I["validate_gold"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
```

### Task Descriptions

| Task | Responsibility |
|---|---|
| generate_and_upload | Generate synthetic data and upload ORC files |
| create_bronze | Create Bronze views |
| validate_bronze | Validate Bronze data |
| create_silver | Create Silver tables |
| transform_silver | Execute Silver transformations |
| validate_silver | Validate Silver records |
| create_gold | Create Gold tables |
| aggregate_gold | Execute Gold aggregations |
| validate_gold | Validate Gold metrics |

Each task depends on the successful completion of its upstream task.

---

## Project Structure

```text
FinDataFlow/
│
├── .env.example
├── .gitignore
├── README.md
│
├── docker-compose.yaml
├── docker-compose.airflow.yaml
│
├── Dockerfile
├── Dockerfile.airflow
│
├── requirements.txt
├── requirements-airflow.txt
│
├── clickhouse/
│   ├── named_collections.xml
│   └── user_permissions.xml
│
├── dags/
│   └── findataflow_pipeline.py
│
├── src/
│   ├── generate.py
│   ├── main.py
│   ├── minio.py
│   └── schema.py
│
├── sql/
│   ├── bronze/
│   │   └── bronze_external_tables.sql
│   │
│   ├── silver/
│   │   ├── create_silver_tables.sql
│   │   └── transformations.sql
│   │
│   └── gold/
│       ├── create_gold_tables.sql
│       └── aggregations.sql
│
├── tests/
│   ├── bronze/
│   │   └── validate_bronze.sql
│   │
│   ├── silver/
│   │   └── validate_silver.sql
│   │
│   ├── gold/
│   │   └── validate_gold.sql
│   │
│   └── src/
│       ├── test_generate.py
│       ├── test_minio.py
│       └── test_schema.py
│
└── images/
    ├── airflow_dags.png
    ├── airflow_tasks.png
    ├── clickhouse_sql_ui.png
    ├── docker_container.png
    └── minio_ui.png
```

---

## Getting Started

### Prerequisites

Install the following:

- Git
- Docker Desktop
- Docker Compose

Ensure Docker Desktop is running before starting the project.

### Clone the Repository

```bash
git clone https://github.com/David-Ose-Mike/FinDataFlow.git
```

Navigate into the project:

```bash
cd FinDataFlow
```

---

## Environment Configuration

FinDataFlow uses environment variables to configure its services.

Copy the environment template.

On PowerShell:

```powershell
Copy-Item .env.example .env
```

On Linux or macOS:

```bash
cp .env.example .env
```

Configure the required credentials before starting the services.

### MinIO Configuration

```dotenv
BUCKET_NAME=findataflow-bronze
MINIO_ENDPOINT=http://minio:9000

MINIO_ACCESS_KEY=findataflowadmin
MINIO_SECRET_KEY=
```

### ClickHouse Configuration

```dotenv
CLICKHOUSE_DB=findataflow-silver

CLICKHOUSE_USER=clickhouse_user
CLICKHOUSE_PASSWORD=

CLICKHOUSE_HOST=clickhouse
CLICKHOUSE_PORT=8123
```

The SQL scripts explicitly create and use the `bronze`, `silver`, and `gold` databases.

### Airflow Configuration

```dotenv
AIRFLOW_DB_NAME=airflow
AIRFLOW_DB_USER=airflow
AIRFLOW_DB_PASSWORD=

AIRFLOW_PORT=8081

AIRFLOW_UI_USER=admin
AIRFLOW_UI_PASSWORD=

AIRFLOW_JWT_SECRET=
```

Set unique, secure values for all blank secrets.

Never commit the actual `.env` file to Git.

---

## Running the Pipeline

### Step 1: Build and Start Docker Services

Run:

```bash
docker compose -f docker-compose.yaml -f docker-compose.airflow.yaml up -d --build
```

This starts the project's containerized infrastructure.

### Step 2: Verify Container Status

```bash
docker compose -f docker-compose.yaml -f docker-compose.airflow.yaml ps -a
```

The main services include:

- MinIO
- ClickHouse
- Python generator
- Airflow PostgreSQL
- Airflow API server
- Airflow scheduler
- Airflow DAG processor

The generator is a one-time process and may exit successfully after uploading its files.

### Step 3: Access Service Interfaces

| Service | Address |
|---|---|
| Airflow UI | http://localhost:8081 |
| MinIO Console | http://localhost:9001 |
| ClickHouse HTTP | http://localhost:8123 |

### Step 4: Trigger the Airflow DAG

1. Open the Airflow UI.
2. Log in using your configured credentials.
3. Locate `findataflow_pipeline`.
4. Trigger a new DAG run.
5. Monitor task execution.
6. Confirm all nine tasks complete successfully.

### Step 5: Verify ClickHouse Results

Access the ClickHouse container:

```bash
docker exec -it findataflow-clickhouse clickhouse-client --user clickhouse_user --password
```

Enter your configured password when prompted.

List the databases:

```sql
SHOW DATABASES;
```

List the Silver tables:

```sql
SHOW TABLES FROM silver;
```

Check historical accounts:

```sql
SELECT count()
FROM silver.accounts;
```

Check current-state accounts:

```sql
SELECT count()
FROM silver.accounts_current;
```

Check Gold metrics:

```sql
SELECT *
FROM gold.daily_transaction_metrics
LIMIT 10;
```

---

## Data Quality and Validation

FinDataFlow implements validation checks at each Medallion layer.

Validation scripts use ClickHouse `throwIf()` assertions.

When a validation condition fails, ClickHouse raises an error, causing the corresponding Airflow task to fail.

### Bronze Validation

File:

`tests/bronze/validate_bronze.sql`

Validates the Bronze processing stage before Silver execution.

### Silver Validation

File:

`tests/silver/validate_silver.sql`

Checks include:

- Expected physical table count
- Expected record counts
- Duplicate business keys
- Mandatory column types
- Organisation isolation
- Latest duplicate version selection
- Current-state record counts
- Current-state uniqueness
- Latest processing date

### Expected Silver Record Counts

| Table | Expected Records |
|---|---:|
| Accounts | 315 |
| Contacts | 210 |
| Advisors | 63 |
| Securities | 126 |
| Portfolios | 315 |
| Transactions | 630 |
| Holdings | 630 |
| Trades | 630 |
| Fee Schedules | 315 |
| Statements | 315 |

### Gold Validation

File:

`tests/gold/validate_gold.sql`

Checks include:

- Gold database existence
- Expected Gold tables
- Expected record counts
- Aggregation uniqueness
- Organisation coverage
- Processing date coverage
- Transaction metric reconciliation
- Account metric reconciliation
- Portfolio metric reconciliation

These checks help ensure that Gold aggregations remain consistent with Silver records.

### Python Unit Tests

Python tests are located in:

`tests/src/`

The test files include:

- `test_generate.py`
- `test_minio.py`
- `test_schema.py`

Run them in an environment with the project dependencies and Pytest installed:

```bash
python -m pytest tests/src -v
```

---

## Pipeline Execution Results

The project has been tested through Docker and Apache Airflow.

### Data Generation

The generator successfully uploaded:

**210 Apache ORC files**

This matches the configured:

- 10 financial entities
- 3 organisations
- 7 processing dates

### Silver Processing

Silver transformations populate the 10 physical financial tables.

The current-state views provide the latest available records while preserving historical data.

### Gold Processing

The expected analytical outputs are:

| Metric Table | Records |
|---|---:|
| Daily Transaction Metrics | 21 |
| Daily Account Metrics | 21 |
| Daily Portfolio Metrics | 315 |

### Airflow Execution

The complete DAG has been executed successfully, including the Bronze, Silver, and Gold validation stages.

---

## Project Screenshots

The following screenshots illustrate the containerized infrastructure, storage, analytical database, and orchestration interface.

### 1. Apache Airflow DAGs

Shows the Airflow DAG interface.

images/airflow_dags.png

### 2. Apache Airflow Task Execution

Shows the pipeline task execution interface.

images/airflow_tasks.png

### 3. ClickHouse SQL Interface

Shows the ClickHouse SQL interface used to inspect and query financial datasets.

images/clickhouse_sql_ui.png

### 4. Docker Infrastructure

Shows the Docker containers used by FinDataFlow.

images/docker_container.png

### 5. MinIO Object Storage

Shows the MinIO object storage interface.

images/minio_ui.png

---

## Failure Handling

FinDataFlow uses dependency-based failure handling.

Each processing stage depends on the successful completion of the previous stage.

For example:

- Bronze validation must succeed before Silver creation.
- Silver validation must succeed before Gold creation.
- Gold validation determines whether the final pipeline stage succeeds.

If a task fails, its dependent downstream tasks do not execute under Airflow's default trigger rules.

This prevents the pipeline from continuing through later processing stages after a detected failure.

### Full-Refresh Behavior

Silver and Gold transformations use a truncate-and-rebuild strategy.

This approach is appropriate for the project's relatively small synthetic dataset.

However, a refresh is not transactional. If an insertion fails after a table has been truncated, the affected table may remain empty or partially populated until a successful rerun.

The validation gates stop downstream execution but do not automatically restore previously published data.

---

## Optional Scheduling

The Airflow DAG currently uses:

```python
schedule=None
```

This means pipeline runs are triggered manually.

To enable scheduled execution, modify the DAG configuration.

For example:

```python
schedule="@daily"
```

After updating the DAG, allow Airflow to reload the configuration and enable the DAG.

**Note:** The synthetic dataset currently covers a fixed seven-day period. Enabling daily scheduling does not automatically extend the generated processing dates.

Automatic scheduling is optional and is not required for the current project.

---

## Troubleshooting

### Docker Is Not Running

If Docker commands fail to connect to the Docker daemon, start Docker Desktop and verify that the engine is running.

### Airflow Cannot Find a SQL File

Confirm that the SQL filename matches the path referenced in the DAG.

For example:

```text
sql/silver/create_silver_tables.sql
```

Also confirm that the SQL directory is mounted inside the Airflow container.

### ClickHouse Connection Failure

Check that:

- The ClickHouse container is running.
- The service is healthy.
- Environment variables are correct.
- The configured credentials match the ClickHouse server.

### MinIO Connection Failure

Verify:

- MinIO is running.
- The configured endpoint is correct.
- Access credentials are valid.
- The required bucket and ORC objects exist.

### Validation Failure

Inspect the failed Airflow task logs.

Check whether:

- Expected record counts have changed.
- Source data is missing.
- Duplicate records were not resolved correctly.
- Transformations produced unexpected results.

### Inspect Docker Logs

```bash
docker logs findataflow-airflow-scheduler --tail 100
```

```bash
docker logs findataflow-clickhouse --tail 100
```

```bash
docker logs findataflow-minio --tail 100
```

### Stop the Project

```bash
docker compose -f docker-compose.yaml -f docker-compose.airflow.yaml down
```

This stops and removes the project's containers without deleting its named data volumes.

---

## Design Considerations

FinDataFlow is designed as a local, reproducible data engineering demonstration.

### Full-Refresh Processing

The project uses full-refresh transformations rather than incremental loading.

This simplifies execution and testing for the relatively small dataset.

### Synthetic Data

All financial records are generated for demonstration and testing.

No real customer financial information is required.

### Fixed Validation Expectations

Several SQL validation checks use expected record counts based on the configured dataset.

Changing the number of organisations, processing dates, or generated records may require updating those assertions.

### Containerized Development

Docker Compose provides a consistent environment for running the services locally.

### Production Considerations

A production deployment would require additional consideration of:

- Transactional or staged refreshes
- Secret management
- Version-pinned container images
- Monitoring and operational alerting
- Backup and recovery procedures
- Access controls
- Larger-scale data processing

These capabilities are outside the current project's scope.

---

## Conclusion

FinDataFlow demonstrates the implementation of an end-to-end financial data engineering pipeline using modern open-source technologies.

The project combines synthetic data generation, object storage, SQL-based transformations, analytical aggregation, automated validation, and workflow orchestration.

Its Medallion Architecture separates source data access, data cleansing, and analytical processing into clearly defined layers.

Apache Airflow coordinates execution and ensures that downstream tasks depend on successful upstream processing.

The result is a reproducible, containerized financial data pipeline that demonstrates practical data engineering concepts.

---

## Repository

**GitHub:** https://github.com/David-Ose-Mike/FinDataFlow

**Technologies:** Python | MinIO | Apache ORC | ClickHouse | Apache Airflow | PostgreSQL | Docker | SQL

---

**FinDataFlow | Financial Data Engineering Pipeline**

---

**Author:** Mike David  
**GitHub:** [David-Ose-Mike](https://github.com/David-Ose-Mike)