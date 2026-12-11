-- =============================================================================
-- TeddyOS 12/2026 Security Baseline for `open-affiliate` (PostgreSQL)
-- Inspired by DigitaxVN RLS & Role Hardening. Review before applying to production!
-- =============================================================================

CREATE SCHEMA IF NOT EXISTS semantic;

-- 1. Create dedicated read-only role for AI Agents / Read-Only DB MCP (set password via vault)
-- CREATE ROLE open_affiliate_ai_readonly NOINHERIT LOGIN PASSWORD 'REPLACE_WITH_VAULT_SECRET';

REVOKE ALL ON SCHEMA public FROM open_affiliate_ai_readonly;
GRANT USAGE ON SCHEMA semantic TO open_affiliate_ai_readonly;
ALTER DEFAULT PRIVILEGES IN SCHEMA semantic GRANT SELECT ON TABLES TO open_affiliate_ai_readonly;

-- 2. Enforce read-only + resource ceilings at the database layer
ALTER ROLE open_affiliate_ai_readonly SET default_transaction_read_only = on;
ALTER ROLE open_affiliate_ai_readonly SET statement_timeout = '5s';
ALTER ROLE open_affiliate_ai_readonly SET lock_timeout = '1s';
ALTER ROLE open_affiliate_ai_readonly SET work_mem = '32MB';

-- 3. Template RLS policy for multi-tenant tables (apply per table)
-- ALTER TABLE public.<business_table> ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.<business_table> FORCE ROW LEVEL SECURITY;
-- CREATE POLICY tenant_isolation ON public.<business_table>
--   USING (tenant_id = current_setting('app.tenant_id', true));

-- 4. Example PII-free Gold View in semantic schema
-- CREATE OR REPLACE VIEW semantic.v_kpi_daily AS
-- SELECT (created_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::DATE AS metric_date_vn,
--        COUNT(*)::BIGINT AS total_records
-- FROM public.<business_table>
-- GROUP BY 1;
