# ⚡ Snowflake – Quick Revision Notes

## 1. Architecture (3 Independent Layers)
- **Storage:** Compressed **micro-partitions** (~50–500 MB uncompressed each) with column metadata for **partition pruning**.
- **Compute:** **Virtual Warehouses** (`XSMALL`–`6XLARGE`, multi-cluster) run queries; scale independently of storage.
- **Cloud Services:** Auth, access control, query optimization, metadata, and transaction coordination.

---

## 2. Caching (3 Levels)
- **Result Cache:** Reuses exact query results (24h default when eligible and underlying data/query match).
- **Local Disk Cache:** Caches active micro-partitions on the running warehouse node; lost on suspend/resize.
- **Metadata Cache:** Uses stats (min/max, distinct counts, row counts) to prune partitions and answer metadata-only queries fast.

> **Cost rule:** Suspending a warehouse stops compute billing; **storage billing continues**.

---

## 3. Tables & Views Cheat Sheet

| Object | Stores Data? | Time Travel | Fail-safe | Best Use |
| :--- | :--- | :--- | :--- | :--- |
| **Table** (Permanent) | Yes | Configurable (up to 90d Enterprise+) | 7 days | Core production data |
| **Transient Table** | Yes | Up to 1 day (0 default) | None | Staging, intermediate ETL |
| **Temporary Table** | Yes (session only) | Up to 1 day (0 default) | None | Scratch data in a session |
| **View** | No | Via underlying table | Via underlying table | Reusable SQL logic |
| **Materialized View** | Yes (precomputed) | Via underlying MV | Via underlying MV | Fast repeated aggregations/filters |
| **Secure View** | No | Via underlying table | Via underlying table | Hide view SQL / sensitive logic |

---

## 4. Access Control (RBAC)
- **Hierarchy:** `User` → `Role` → `Privileges` on `Securable Objects`.
- **Golden rule:** Accessing a schema/table requires `USAGE` on parent **Database** + **Schema**, plus object privilege (`SELECT`, `INSERT`, etc.).
- **Key SQL:**
  ```sql
  CREATE ROLE ANALYST_ROLE;
  GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE ANALYST_ROLE;
  GRANT USAGE ON DATABASE ECOMMERCE_DEMO TO ROLE ANALYST_ROLE;
  GRANT USAGE ON SCHEMA ECOMMERCE_DEMO.RAW TO ROLE ANALYST_ROLE;
  GRANT SELECT ON ALL TABLES IN SCHEMA ECOMMERCE_DEMO.RAW TO ROLE ANALYST_ROLE;
  GRANT SELECT ON FUTURE TABLES IN SCHEMA ECOMMERCE_DEMO.RAW TO ROLE ANALYST_ROLE;
  GRANT ROLE ANALYST_ROLE TO USER RAJ;
  ```

---

## 5. Ingestion: Stages, `COPY INTO` & Snowpipe
- **Stages:** **Internal** (User `@~`, Table `@%tbl`, Named `@stg`—use `PUT`/`LIST`) vs **External** (`s3://`, `azure://`, `gcs://` via `STORAGE INTEGRATION`).
- **Bulk (`COPY INTO`):** Batch loads from stages with `FILE FORMAT` and `ON_ERROR` (`ABORT_STATEMENT`, `CONTINUE`, `SKIP_FILE`, `SKIP_FILE_<n>`). Check history with `COPY_HISTORY(...)`.
- **Continuous (`Snowpipe`):** Event-driven (`AUTO_INGEST = TRUE`) micro-batch loads when cloud notifications fire. Monitor with `SYSTEM$PIPE_STATUS(...)`; backfill with `ALTER PIPE ... REFRESH`.

---

## 6. Cloning, Time Travel & Fail-safe
- **Zero-Copy Cloning:** Metadata-only copy sharing micro-partitions (`CREATE TABLE ... CLONE ...`); extra storage only accrues as diverged data changes.
- **Time Travel:** Query/restore/clone historical state (`AT (OFFSET => -300)`, `BEFORE (TIMESTAMP => ...)`, `BEFORE (STATEMENT => '<id>')`, `UNDROP TABLE ...`).
- **Fail-safe:** 7-day post-Time-Travel disaster recovery on permanent tables via **Snowflake Support** only (not SQL).

---

## 7. CDC & Automation: Streams + Tasks
- **Stream:** Tracks `INSERT`, `UPDATE`, `DELETE` via offset using `METADATA$ACTION`, `METADATA$ISUPDATE`, `METADATA$ROW_ID`. Offset advances only after a **committed DML** transaction consumes it.
- **Task:** Scheduled (`SCHEDULE = '1 MINUTE'`) or DAG-chained SQL job; gate runs with `WHEN SYSTEM$STREAM_HAS_DATA('STREAM_NAME')`. Must `RESUME` after creation.

---

## 8. Sharing & End-to-End Flow
- **Data Sharing:** Zero-copy cross-account sharing via `CREATE SHARE` + `GRANT ... TO SHARE`; **Reader Accounts** for non-Snowflake consumers; **Snowflake Marketplace** for data products.
- **Pipeline Flow:** `S3` → `External Stage` → `Snowpipe` → `RAW Table` → `Stream` → `Task (MERGE)` → `CLEAN Table` → `Reporting View`.
