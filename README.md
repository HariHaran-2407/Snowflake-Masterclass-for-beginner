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
