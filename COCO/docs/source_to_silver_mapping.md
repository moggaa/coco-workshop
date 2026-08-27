# Source-to-Silver Column Mapping Reference

Complete mapping for all 4 sources feeding `COCO_WORKSHOP.PIPELINE_LAB.SILVER_AP_INVOICES`.

## Silver Schema (16 columns)

| # | Silver Column | Type | Required | Notes |
|---|---------------|------|----------|-------|
| 1 | INVOICE_ID | VARCHAR(20) | Yes | Source system PK |
| 2 | INVOICE_NUMBER | VARCHAR(30) | Yes | Business-facing number; Baan dedup key |
| 3 | VENDOR_ID | VARCHAR(15) | Yes | Supplier/vendor identifier |
| 4 | VENDOR_NAME | VARCHAR(100) | Yes | May contain UTF-8 special chars (Baan) |
| 5 | INVOICE_DATE | DATE | Yes | |
| 6 | DUE_DATE | DATE | Yes | |
| 7 | INVOICE_AMOUNT | NUMBER(18,2) | Yes | Original currency; no FX conversion |
| 8 | CURRENCY_CODE | VARCHAR(3) | Yes | ISO 4217 |
| 9 | PAYMENT_TERMS | VARCHAR(20) | Yes | As-is from source (not normalized) |
| 10 | PO_NUMBER | VARCHAR(20) | No | ~15% NULL for Baan service invoices |
| 11 | LINE_DESCRIPTION | VARCHAR(200) | No | Free text |
| 12 | GL_ACCOUNT | VARCHAR(20) | Yes | Source-native format; no cross-map |
| 13 | COST_CENTER | VARCHAR(20) | Yes | Source-native format |
| 14 | APPROVAL_STATUS | VARCHAR(20) | Yes | Normalized: APPROVED or PENDING |
| 15 | CREATED_AT | TIMESTAMP_NTZ | Yes | UTC |
| 16 | SOURCE_SYSTEM | VARCHAR(6) | Yes | SAP, ORACLE, BAAN, or WORKDAY |

## Per-Source Mapping

### SAP → Silver

| Source Column | Silver Column | Transform |
|---------------|---------------|-----------|
| INVOICE_ID | INVOICE_ID | Direct |
| INVOICE_NUMBER | INVOICE_NUMBER | Direct |
| VENDOR_ID | VENDOR_ID | Direct |
| VENDOR_NAME | VENDOR_NAME | Direct |
| INVOICE_DATE | INVOICE_DATE | Direct |
| DUE_DATE | DUE_DATE | Direct |
| INVOICE_AMOUNT | INVOICE_AMOUNT | Direct |
| CURRENCY_CODE | CURRENCY_CODE | Direct |
| PAYMENT_TERMS | PAYMENT_TERMS | Direct |
| PO_NUMBER | PO_NUMBER | Direct |
| LINE_DESCRIPTION | LINE_DESCRIPTION | Direct |
| GL_ACCOUNT | GL_ACCOUNT | Direct |
| COST_CENTER | COST_CENTER | Direct |
| APPROVAL_STATUS | APPROVAL_STATUS | CASE: APPROVED→APPROVED, PENDING→PENDING |
| CREATED_AT | CREATED_AT | Direct |
| SAP_COMPANY_CODE | — | Dropped (BR-008) |
| SAP_DOCUMENT_TYPE | — | Dropped (BR-008) |

### Oracle → Silver

| Source Column | Silver Column | Transform |
|---------------|---------------|-----------|
| INV_ID | INVOICE_ID | Direct |
| INV_NUM | INVOICE_NUMBER | Direct |
| SUPPLIER_ID | VENDOR_ID | Direct |
| SUPPLIER_NAME | VENDOR_NAME | Direct |
| INV_DATE | INVOICE_DATE | Direct |
| PAYMENT_DUE_DATE | DUE_DATE | Direct |
| TOTAL_AMOUNT | INVOICE_AMOUNT | Direct |
| CURRENCY | CURRENCY_CODE | Direct |
| TERMS_CODE | PAYMENT_TERMS | Direct |
| PURCHASE_ORDER | PO_NUMBER | Direct |
| DESCRIPTION | LINE_DESCRIPTION | Direct |
| ACCOUNT_CODE | GL_ACCOUNT | Direct |
| DEPT_CODE | COST_CENTER | Direct |
| STATUS | APPROVAL_STATUS | CASE: VALIDATED→APPROVED, APPROVED→APPROVED, else→PENDING |
| CREATION_DATE | CREATED_AT | Direct |
| ORACLE_ORG_ID | — | Dropped (BR-008) |
| ORACLE_SOURCE | — | Dropped (BR-008) |

### Baan → Silver

| Source Column | Silver Column | Transform |
|---------------|---------------|-----------|
| BAN_INVOICE_ID | INVOICE_ID | Direct |
| BAN_INVOICE_REF | INVOICE_NUMBER | Direct (dedup key) |
| BAN_VENDOR_CODE | VENDOR_ID | Direct |
| BAN_VENDOR_DESC | VENDOR_NAME | Direct |
| BAN_INV_DATE | INVOICE_DATE | Direct |
| BAN_PAY_DATE | DUE_DATE | Direct |
| BAN_AMOUNT | INVOICE_AMOUNT | Direct |
| BAN_CURR | CURRENCY_CODE | Direct |
| BAN_PAY_TERMS | PAYMENT_TERMS | Direct (as-is) |
| BAN_PO_REF | PO_NUMBER | Direct (nullable) |
| BAN_LINE_DESC | LINE_DESCRIPTION | Direct |
| BAN_GL_CODE | GL_ACCOUNT | Direct |
| BAN_COST_CTR | COST_CENTER | Direct |
| BAN_STATUS | APPROVAL_STATUS | CASE: POSTED→APPROVED, APPROVED→APPROVED, PENDING→PENDING |
| BAN_CREATED | CREATED_AT | Direct (UTC) |
| BAN_COMPANY | — | Dropped (BR-008) |

**Dedup:** QUALIFY ROW_NUMBER() OVER (PARTITION BY BAN_INVOICE_REF ORDER BY BAN_CREATED DESC) = 1

### Workday → Silver

| Source Column | Silver Column | Transform |
|---------------|---------------|-----------|
| WD_INVOICE_ID | INVOICE_ID | Direct |
| WD_INVOICE_NUM | INVOICE_NUMBER | Direct |
| WD_SUPPLIER_ID | VENDOR_ID | Direct |
| WD_SUPPLIER_NAME | VENDOR_NAME | Direct |
| WD_INVOICE_DATE | INVOICE_DATE | Direct |
| WD_DUE_DATE | DUE_DATE | Direct |
| WD_AMOUNT | INVOICE_AMOUNT | Direct |
| WD_CURRENCY | CURRENCY_CODE | Direct |
| WD_PAY_TERMS | PAYMENT_TERMS | Direct (as-is) |
| WD_PO_NUMBER | PO_NUMBER | Direct |
| WD_MEMO | LINE_DESCRIPTION | Direct |
| WD_LEDGER_ACCOUNT | GL_ACCOUNT | Direct |
| WD_COST_CENTER | COST_CENTER | Direct |
| WD_APPROVAL_STATUS | APPROVAL_STATUS | CASE: Approved→APPROVED, In Review→PENDING |
| WD_CREATED_DATE | CREATED_AT | Direct (UTC) |
| WD_TENANT_ID | — | Dropped (BR-008) |
