```markdown
# ❄️ Snowflake – Beginner to Advanced Notes

## 1. What is Snowflake?

Snowflake is a cloud-based data platform used for:

* Data warehousing
* Data engineering
* Data analytics
* Data sharing
* Data pipelines
* Data processing

It runs on cloud platforms such as **AWS**, **Azure**, and **Google Cloud**.

### Unique Snowflake Architecture

Snowflake uses a three-layer architecture:

1. **Database Storage Layer**
   * Stores structured and semi-structured data.
   * Data is automatically compressed and organized into micro-partitions.
   * Storage is managed by Snowflake.
2. **Compute Layer**
   * Uses Virtual Warehouses to execute SQL queries.
   * Compute and storage are independent.
   * Multiple warehouses can access the same data.
3. **Cloud Services Layer**
   * Handles authentication and security.
   * Manages query optimization.
   * Handles metadata and access control.
   * Coordinates transactions.

### Architecture Flow

```text
              Users / Applications
                      |
                      v
              Cloud Services
          (Security, Metadata,
           Query Optimization)
                      |
          -------------------------
          |                       |
          v                       v
     Warehouse 1             Warehouse 2
       (Compute)                (Compute)
          |                       |
          -----------+-------------
                     |
                     v
              Storage Layer
             (Micro-partitions)

```

> **Key advantage:** Compute and storage can scale independently.

---

## 2. Warehouses, Storage, Compute and Caching

### Virtual Warehouse

A Virtual Warehouse is a compute resource used to execute SQL queries.

```sql
CREATE WAREHOUSE COMPUTE_WH
WITH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;

```

#### Important Warehouse Properties

| Property | Description |
| --- | --- |
| `WAREHOUSE_SIZE` | Controls compute capacity |
| `AUTO_SUSPEND` | Automatically stops idle warehouse |
| `AUTO_RESUME` | Automatically starts warehouse when needed |
| `MULTI_CLUSTER` | Supports scaling out |
| `SCALING_POLICY` | Controls cluster scaling behavior |

```sql
USE WAREHOUSE COMPUTE_WH;

ALTER WAREHOUSE COMPUTE_WH
SET WAREHOUSE_SIZE = 'SMALL';

ALTER WAREHOUSE COMPUTE_WH SUSPEND;

ALTER WAREHOUSE COMPUTE_WH RESUME;

DROP WAREHOUSE COMPUTE_WH;

```

### Compute vs Storage

* **Compute:** Executes queries.
* **Storage:** Stores data.
* Compute costs depend on warehouse usage.
* Storage costs depend on stored data.
* Suspending a warehouse stops its compute consumption, but storage continues to incur charges.

### Caching in Snowflake

Snowflake has three important caching mechanisms:

1. **Result Cache**
* Stores previous query results.
* Can return results without executing the query again when eligible.


2. **Warehouse Local Disk Cache**
* Caches data accessed by a running warehouse.
* Helps reduce repeated storage reads.


3. **Metadata Cache**
* Uses metadata to optimize query execution and data access.



**Example:**

```sql
SELECT SUM(SALES)
FROM SALES_RAW;

```

Running the same eligible query again may use the result cache.

### Micro-partitions

Snowflake automatically divides table data into compressed micro-partitions.

**Important points:**

* Typically around 50–500 MB of uncompressed data per micro-partition.
* Stores metadata about column values.
* Supports partition pruning.
* Improves query performance by avoiding unnecessary data scans.
* Managed automatically by Snowflake.

**Example:**

```sql
SELECT *
FROM SALES_RAW
WHERE DATE_TEXT = '2025-12-01';

```

Snowflake uses micro-partition metadata to skip irrelevant partitions where possible.

---

## 3. Role-Based Access Control (RBAC)

RBAC means controlling access to Snowflake resources using roles and privileges.

### Main Components

* **User:** Person or service accessing Snowflake.
* **Role:** Collection of permissions.
* **Privilege:** Permission to perform an operation.
* **Grant:** Assigns a privilege or role.
* **Revoke:** Removes a privilege or role.

### Create Role

```sql
CREATE ROLE ANALYST_ROLE;

```

### Grant Permissions

```sql
GRANT USAGE ON WAREHOUSE COMPUTE_WH
TO ROLE ANALYST_ROLE;

GRANT USAGE ON DATABASE ECOMMERCE_DEMO
TO ROLE ANALYST_ROLE;

GRANT USAGE ON SCHEMA ECOMMERCE_DEMO.RAW
TO ROLE ANALYST_ROLE;

GRANT SELECT ON ALL TABLES IN SCHEMA
ECOMMERCE_DEMO.RAW
TO ROLE ANALYST_ROLE;

GRANT SELECT ON ALL VIEWS IN SCHEMA
ECOMMERCE_DEMO.RAW
TO ROLE ANALYST_ROLE;

```

### Create User

```sql
CREATE USER RAJ
PASSWORD = 'Use_A_Strong_Secret'
DEFAULT_ROLE = ANALYST_ROLE
MUST_CHANGE_PASSWORD = TRUE;

```

### Assign Role to User

```sql
GRANT ROLE ANALYST_ROLE TO USER RAJ;

```

### Revoke Permission

```sql
REVOKE SELECT ON TABLE SALES_RAW
FROM ROLE ANALYST_ROLE;

```

### Future Grants

Automatically grant permissions on future tables.

```sql
GRANT SELECT ON FUTURE TABLES IN SCHEMA
ECOMMERCE_DEMO.RAW
TO ROLE ANALYST_ROLE;

```

> **Important:** A role needs appropriate `USAGE` privileges on its parent database and schema to access objects.

---

## 4. Databases, Schemas, Tables and Views

### Database

A database is a logical container for schemas.

```sql
CREATE DATABASE ECOMMERCE_DEMO;

SHOW DATABASES;

USE DATABASE ECOMMERCE_DEMO;

```

### Schema

A schema organizes database objects.

```sql
CREATE SCHEMA RAW;

CREATE SCHEMA CLEAN;

SHOW SCHEMAS;

```

### Table

Tables store actual data.

```sql
CREATE TABLE CUSTOMER (
    CUSTOMER_ID VARCHAR,
    CUSTOMER_NAME VARCHAR,
    EMAIL VARCHAR
);

```

Insert data:

```sql
INSERT INTO CUSTOMER
VALUES ('C101', 'Raj', 'raj@example.com');

```

Read data:

```sql
SELECT * FROM CUSTOMER;

```

### Temporary Table

Exists only during the current session.

```sql
CREATE TEMP TABLE CLIENTS (
    CLIENT_ID VARCHAR
);

```

### Transient Table

Persists until explicitly dropped but has no Fail-safe protection.

```sql
CREATE TRANSIENT TABLE TEMP_SALES (
    SALE_ID NUMBER,
    AMOUNT NUMBER
);

```

### Views

A view is a saved SQL query. It does not normally store its own copy of the underlying data.

```sql
CREATE OR REPLACE VIEW TOTAL_VIEW AS
SELECT
    SUM(BOOKING_AMOUNT) AS TOTAL_AMOUNT,
    MAX(NIGHTS_BOOKED) AS MAX_NIGHTS
FROM BOOKINGS;

SELECT * FROM TOTAL_VIEW;

```

### Materialized Views

Materialized views store precomputed query results and are maintained by Snowflake.

```sql
CREATE MATERIALIZED VIEW SALES_MV AS
SELECT
    DATE_OF_SALES,
    SUM(SALES_AMOUNT) AS TOTAL_SALES
FROM SALES_TABLE
GROUP BY DATE_OF_SALES;

```

Useful for frequently executed queries, but additional storage and maintenance costs apply. Materialized views have query-definition restrictions.

### Secure Views

Secure views help protect the underlying view definition and data exposure.

```sql
CREATE SECURE VIEW TOTAL_SECURE_VIEW AS
SELECT
    SUM(BOOKING_AMOUNT) AS TOTAL_AMOUNT
FROM BOOKINGS;

```

| Object | Stores Data? |
| --- | --- |
| Table | Yes |
| View | No separate result storage |
| Materialized View | Yes, precomputed results |
| Temporary Table | Yes, temporary |
| Transient Table | Yes |

---

## 5. Stages in Snowflake

A Stage is a location where files are stored before loading into Snowflake or after unloading data.

### 1. Internal Stage

Files are stored inside Snowflake-managed storage.

* **Types:** User Stage, Table Stage, Named Internal Stage

Create named internal stage:

```sql
CREATE OR REPLACE STAGE STG_ECOMMERCE;

```

List files:

```sql
LIST @STG_ECOMMERCE;

```

### 2. External Stage

References an external cloud storage location such as AWS S3, Azure Blob Storage, or Google Cloud Storage.

```sql
CREATE OR REPLACE STAGE S3_STAGE
URL = 's3://my-bucket/snow/'
STORAGE_INTEGRATION = S3_INT
FILE_FORMAT = SALES_CSV_FORMAT;

```

### 3. Named Stage

A named stage is a reusable database object (can be Internal or External).

```sql
CREATE STAGE MY_STAGE;

```

Upload files to an internal stage using SnowSQL or a supported client:

```sql
PUT file://daily_sales.csv @MY_STAGE;

```

---

## 6. File Formats and COPY INTO

File formats tell Snowflake how to interpret files.

### Create CSV File Format

```sql
CREATE OR REPLACE FILE FORMAT SALES_CSV_FORMAT
    TYPE = CSV
    FIELD_DELIMITER = ','
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    SKIP_HEADER = 1
    NULL_IF = ('NULL', 'null', '');

```

Other supported formats include: `CSV`, `JSON`, `PARQUET`, `AVRO`, `ORC`, `XML`.

### Create Target Table

```sql
CREATE TABLE SALES_RAW (
    DATE_TEXT STRING,
    SALES_TEXT STRING
);

```

### COPY INTO – Bulk Loading

Loads staged files into Snowflake tables.

```sql
COPY INTO SALES_RAW
FROM @STG_ECOMMERCE
FILE_FORMAT = (
    FORMAT_NAME = SALES_CSV_FORMAT
)
ON_ERROR = 'CONTINUE';

```

Other `ON_ERROR` options: `ABORT_STATEMENT`, `CONTINUE`, `SKIP_FILE`, `SKIP_FILE_n`.

Check loaded data:

```sql
SELECT * FROM SALES_RAW;

```

Check load history:

```sql
COPY_HISTORY(
    TABLE_NAME => 'SALES_RAW',
    START_TIME => DATEADD('HOUR', -24, CURRENT_TIMESTAMP())
);

```

### Bulk Loading vs Continuous Loading

| Bulk Loading | Continuous Loading |
| --- | --- |
| `COPY INTO` | `Snowpipe` |
| Manually or scheduled | Event-driven |
| Loads batches of files | Loads newly arrived files |
| Good for large batches | Good for continuous ingestion |

---

## 7. Snowpipe – Continuous Data Loading

Snowpipe automatically loads files from an external stage when new files arrive.

### Typical Architecture

```text
AWS S3
  |
  | New CSV File
  v
S3 Event Notification
  |
  v
Snowpipe
  |
  v
COPY INTO
  |
  v
Snowflake RAW Table

```

### Step 1: Create Storage Integration

```sql
CREATE OR REPLACE STORAGE INTEGRATION S3_INT
    TYPE = EXTERNAL_STAGE
    STORAGE_PROVIDER = 'S3'
    ENABLED = TRUE
    STORAGE_AWS_ROLE_ARN =
      'arn:aws:iam::<AWS_ACCOUNT_ID>:role/<ROLE_NAME>'
    STORAGE_ALLOWED_LOCATIONS =
      ('s3://my-bucket/snow/');

```

### Step 2: Describe Integration

```sql
DESC INTEGRATION S3_INT;

```

Use the returned AWS IAM details to configure the trust relationship and permissions in AWS.

### Step 3: Create External Stage

```sql
CREATE OR REPLACE STAGE S3_STAGE
    URL = 's3://my-bucket/snow/'
    STORAGE_INTEGRATION = S3_INT
    FILE_FORMAT = SALES_CSV_FORMAT;

```

### Step 4: Create Pipe

```sql
CREATE OR REPLACE PIPE SALES_PIPE
    AUTO_INGEST = TRUE
AS
COPY INTO SALES_RAW
FROM @S3_STAGE
FILE_FORMAT = (
    FORMAT_NAME = SALES_CSV_FORMAT
);

```

### Step 5: Monitor Pipe

```sql
SELECT SYSTEM$PIPE_STATUS('SALES_PIPE');

DESC PIPE SALES_PIPE;

```

For an existing set of staged files:

```sql
ALTER PIPE SALES_PIPE REFRESH;

```

> **Important:** `AUTO_INGEST` requires configuring the cloud event notification integration. Creating the pipe alone does not configure AWS event notifications.

---

## 8. Zero-Copy Cloning

Zero-copy cloning creates a copy of a database, schema, or table without immediately duplicating all underlying storage. Snowflake uses metadata and shared micro-partitions.

```sql
-- Clone a table
CREATE TABLE SALES_BACKUP
CLONE SALES_RAW;

-- Clone a database
CREATE DATABASE ECOMMERCE_BACKUP
CLONE ECOMMERCE_DEMO;

-- Clone a schema
CREATE SCHEMA RAW_BACKUP
CLONE ECOMMERCE_DEMO.RAW;

```

### Advantages

* Fast cloning
* Initial storage-efficient copies
* Useful for testing and development
* Original and cloned objects can change independently

> When changes are made, additional storage may be required.

---

## 9. Time Travel and Fail-safe

### Time Travel

Allows access to historical data and recovery from accidental changes within the configured retention period.

```sql
-- Query historical data (5 minutes ago)
SELECT *
FROM SALES_CLEAN
AT (
    OFFSET => -60*5
);

-- Query before a specific timestamp
SELECT *
FROM SALES_CLEAN
BEFORE (
    TIMESTAMP => '2025-12-09 10:00:00'::TIMESTAMP
);

-- Restore a dropped table
UNDROP TABLE SALES_CLEAN;

-- Clone a table from before a query
CREATE TABLE SALES_RESTORE
CLONE SALES_CLEAN
BEFORE (
    STATEMENT => '<QUERY_ID>'
);

```

### Fail-safe

* Provides a limited additional recovery period after Time Travel.
* Standard Fail-safe retention is 7 days for permanent tables.
* Managed by Snowflake; recovery is performed through Snowflake support.
* Not intended for normal user queries or self-service recovery.

| Feature | Time Travel | Fail-safe |
| --- | --- | --- |
| **Purpose** | Historical queries and recovery | Disaster recovery |
| **User access** | SQL commands | Snowflake support |
| **Permanent tables** | Configurable retention | 7 days |
| **Transient tables** | No Time Travel beyond supported retention (0 days by default) | No Fail-safe |

---

## 10. Streams

A Stream tracks changes made to a source table and supports **Change Data Capture (CDC)** (`INSERT`, `UPDATE`, `DELETE`).

### Create & Read Stream

```sql
CREATE STREAM SALES_STREAM
ON TABLE SALES_RAW;

SELECT * FROM SALES_STREAM;

```

### Important Metadata Columns

| Column | Description |
| --- | --- |
| `METADATA$ACTION` | `INSERT` or `DELETE` |
| `METADATA$ISUPDATE` | Identifies update-related records |
| `METADATA$ROW_ID` | Unique row identifier |

> **Important:** Streams track changes using an offset. They do not store a complete duplicate of the source table. Their offset advances when consumed by a committed DML transaction.

---

## 11. Tasks

Tasks execute SQL statements automatically based on schedules or dependencies.

### Create & Manage Task

```sql
CREATE OR REPLACE TASK SALES_TASK
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '1 MINUTE'
AS
INSERT INTO SALES_CLEAN
SELECT
    DATE_TEXT::DATE,
    SALES_TEXT::NUMBER
FROM SALES_RAW;

-- Resume task
ALTER TASK SALES_TASK RESUME;

-- Suspend task
ALTER TASK SALES_TASK SUSPEND;

-- Check task history
SELECT *
FROM TABLE(
    INFORMATION_SCHEMA.TASK_HISTORY()
);

```

### Streams + Tasks

* **Streams** detect changes.
* **Tasks** process changes automatically.
* Together, they create near-real-time data pipelines.

---

## 12. Data Sharing, Reader Accounts and Marketplace

### Secure Data Sharing

Snowflake allows organizations to share data without physically copying it to another Snowflake account.

* **Advantages:** No traditional file transfer required, shared data is accessed securely, provider controls permissions, and consumers access shared objects.

```sql
CREATE SHARE SALES_SHARE;

GRANT USAGE ON DATABASE ECOMMERCE_DEMO
TO SHARE SALES_SHARE;

GRANT USAGE ON SCHEMA ECOMMERCE_DEMO.RAW
TO SHARE SALES_SHARE;

GRANT SELECT ON TABLE ECOMMERCE_DEMO.RAW.SALES_CLEAN
TO SHARE SALES_SHARE;

```

### Reader Accounts

* Allow data providers to share data with consumers who do not have their own Snowflake account.
* Managed by the provider and carry usage and billing implications.

### Snowflake Marketplace

Allows organizations to discover datasets, access third-party data, obtain data products, and share/distribute data products.

---

## 13. Realistic End-to-End Snowflake Mini Pipeline

### Project: Daily Sales Data Pipeline

#### Architecture

```text
daily_sales.csv
      |
      v
   AWS S3
      |
      v
 External Stage
      |
      v
   Snowpipe
      |
      v
  SALES_RAW
      |
      v
 SALES_STREAM
      |
      v
  SALES_TASK
      |
      v
 SALES_CLEAN
      |
      v
 SALES_REPORT

```

#### Step 1: Create Database and Schema

```sql
CREATE DATABASE IF NOT EXISTS ECOMMERCE_DEMO;
USE DATABASE ECOMMERCE_DEMO;

CREATE SCHEMA IF NOT EXISTS RAW;
USE SCHEMA RAW;

```

#### Step 2: Create File Format

```sql
CREATE OR REPLACE FILE FORMAT SALES_CSV_FORMAT
    TYPE = CSV
    FIELD_DELIMITER = ','
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    SKIP_HEADER = 1;

```

#### Step 3: Create Raw Table

```sql
CREATE OR REPLACE TABLE SALES_RAW (
    DATE_TEXT STRING,
    SALES_TEXT STRING
);

```

#### Step 4: Create External Stage

```sql
CREATE OR REPLACE STAGE S3_STAGE
    URL = 's3://my-bucket/snow/'
    STORAGE_INTEGRATION = S3_INT
    FILE_FORMAT = SALES_CSV_FORMAT;

```

#### Step 5: Create Snowpipe

```sql
CREATE OR REPLACE PIPE SALES_PIPE
    AUTO_INGEST = TRUE
AS
COPY INTO SALES_RAW
FROM @S3_STAGE
FILE_FORMAT = (
    FORMAT_NAME = SALES_CSV_FORMAT
);

```

#### Step 6: Create Clean Table

```sql
CREATE OR REPLACE TABLE SALES_CLEAN (
    SALE_DATE DATE,
    SALE_AMOUNT NUMBER
);

```

#### Step 7: Create Stream

```sql
CREATE OR REPLACE STREAM SALES_STREAM
ON TABLE SALES_RAW;

```

#### Step 8: Create Task

Use `MERGE` to insert new records and update existing records.

```sql
CREATE OR REPLACE TASK SALES_MERGE_TASK
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '1 MINUTE'
WHEN SYSTEM$STREAM_HAS_DATA('SALES_STREAM')
AS
MERGE INTO SALES_CLEAN TGT
USING (
    SELECT
        DATE_TEXT::DATE AS SALE_DATE,
        SALES_TEXT::NUMBER AS SALE_AMOUNT
    FROM SALES_STREAM
    WHERE METADATA$ACTION = 'INSERT'
) SRC
ON TGT.SALE_DATE = SRC.SALE_DATE

WHEN MATCHED THEN
    UPDATE SET
        TGT.SALE_AMOUNT = SRC.SALE_AMOUNT

WHEN NOT MATCHED THEN
    INSERT (
        SALE_DATE,
        SALE_AMOUNT
    )
    VALUES (
        SRC.SALE_DATE,
        SRC.SALE_AMOUNT
    );

-- Resume task
ALTER TASK SALES_MERGE_TASK RESUME;

```

#### Step 9: Create Reporting View

```sql
CREATE OR REPLACE VIEW SALES_REPORT AS
SELECT
    SALE_DATE,
    SALE_AMOUNT,
    SUM(SALE_AMOUNT) OVER (
        ORDER BY SALE_DATE
    ) AS RUNNING_SALES
FROM SALES_CLEAN;

```

#### Step 10: Validate Output

```sql
SELECT * FROM SALES_RAW;
SELECT * FROM SALES_STREAM;
SELECT * FROM SALES_CLEAN;
SELECT * FROM SALES_REPORT;

```

> **Note:** This example assumes one logical sales record per date. For production CDC, handle update and delete events using a stable business key and the stream metadata, including `METADATA$ISUPDATE`. For a full refresh or historical load, use a separate initial bulk-load step.

---

## 14. Snowsight UI – Hands-on Practice

Snowsight is the web-based interface for Snowflake.

### Important Features

* **Worksheets:** Write and execute SQL queries, save SQL scripts, and organize worksheets.
* **Databases:** View databases and schemas, browse tables and views, and inspect table data.
* **Compute:** Create and manage warehouses, resume and suspend warehouses, and monitor warehouse activity.
* **Data:** Load data from local files, create databases and tables, and view staged files.
* **Monitoring:** View Query History, Task History, Copy History, and Warehouse usage.

```

```
