-- =============================================================================
-- TeddyOS 12/2026 DuckDB Production Hardening for `open-affiliate`
-- Prevents VPS OOM and single-writer lock contention. Always open READ_ONLY for AI.
-- =============================================================================

SET memory_limit = '1GB';                 -- <= min(2GB, 25% host RAM)
SET threads = 2;                          -- <= min(4, host CPU cores)
SET temp_directory = '/tmp/duckdb-open-affiliate';
SET max_temp_directory_size = '10GB';
SET allow_persistent_secrets = false;     -- never persist plain credentials to disk
SET preserve_insertion_order = false;     -- lowers RAM usage during scans/aggregations

-- Example: schema-agnostic Parquet read across evolving daily snapshots
-- SELECT * FROM read_parquet('data/gold/*.parquet', union_by_name = true) LIMIT 20;

-- Example: attach SQLite OLTP safely in read-only mode
-- ATTACH 'data/open-affiliate.sqlite' AS oltp_ro (TYPE SQLITE, READ_ONLY);
