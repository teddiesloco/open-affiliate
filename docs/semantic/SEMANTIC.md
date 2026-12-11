# Semantic Layer Contract — `open-affiliate` (`SEMANTIC.md`)

> Chuẩn TeddyOS 12/2026: **Database làm toán, LLM chỉ dịch câu hỏi sang SQL theo hợp đồng này.**
> Mọi AI Agent (Hermes `ags-duckdb-semantic`, Lavie, Amon, Read-Only DB MCP) bắt buộc đọc file này trước khi truy vấn số liệu.

## 1. Access Contract

```yaml
product: "open-affiliate"
profile: "mkt-intel-scraper"
version: "1.0.0"
db_engine: "postgresql-17"
olap_companion: "duckdb-1.5-parquet-readonly"
access_mode: "READ_ONLY"
db_role: "open_affiliate_ai_readonly"
allowed_schema: "semantic"
timezone: "Asia/Ho_Chi_Minh"
currency: "VND"
pii_policy: "NO_RAW_PII"
statement_timeout_ms: 5000
max_rows_per_query: 500
```

## 2. Gold Views & Grain

| View / Parquet | Grain (1 dòng = ?) | Nguồn gốc | PII bị lược |
| :--- | :--- | :--- | :--- |
| `semantic.v_kpi_daily` | 1 `(tenant_slug, metric_date_vn)` | Bảng nghiệp vụ chính | Không lộ email, SĐT, CCCD, mật khẩu, token |

## 3. Governed KPI Dictionary

| Mã KPI | Tên nghiệp vụ | Công thức SQL chuẩn | Điều kiện loại trừ |
| :--- | :--- | :--- | :--- |
| `KPI-001` | Tổng bản ghi hoạt động | `COUNT(*)` trên Gold View theo ngày VN | Loại bản ghi nháp / xóa mềm / test |

## 4. Parameterized Annotated SQL (Guardrails)

```sql
-- @id: Q-SUMMARY-7D
-- @question: "Tóm tắt số liệu 7 ngày gần nhất"
-- @params: lookback_days (INT, 1..365)
SELECT
  metric_date_vn,
  total_records
FROM semantic.v_kpi_daily
ORDER BY metric_date_vn DESC
LIMIT 7;
```

## 5. Reconciliation Gate (0% Lệch Số Trước Go-Live)

1. Đối chiếu ít nhất 5 câu hỏi nghiệp vụ thật bằng SQL tay trên TablePlus / Tabularis / Harlequin.
2. Kiểm tra âm (Negative test): yêu cầu PII, yêu cầu `UPDATE`/`DELETE`, yêu cầu tenant khác phải bị chặn ngay ở tầng DB role/RLS.
