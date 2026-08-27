# SILVER_AP_INVOICES Change Log

## Change: PRD-Based 4-Source Integration

**Date:** 2026-08-27
**Author:** Cortex Code (automated via `prd-to-dt-plan` skill)
**Target:** `COCO_WORKSHOP.PIPELINE_LAB.SILVER_AP_INVOICES`

### Summary

Updated the Silver AP Invoices Dynamic Table from 2 sources (SAP, Oracle) to 4 sources (SAP, Oracle, Baan, Workday) with status normalization and system-specific column removal.

### PRD Inputs

| File | Purpose |
|------|---------|
| `sample_business_requirements_source_onboarding.csv` | New source approval (Baan, Workday) |
| `sample_business_requirements_column_mapping.csv` | Column-level source-to-Silver mapping |
| `sample_business_requirements_business_rules.csv` | Transformation rules (BR-001 through BR-010) |

### Changes Applied

| # | Change | Driven By |
|---|--------|-----------|
| 1 | Added Baan UNION ALL branch | SRC-2025-003 |
| 2 | Added Workday UNION ALL branch | SRC-2025-004 |
| 3 | APPROVAL_STATUS normalized via CASE (all 4 sources) | BR-001 |
| 4 | Baan dedup on INVOICE_NUMBER (QUALIFY ROW_NUMBER) | BR-003 |
| 5 | Removed COMPANY_CODE, SOURCE_DETAIL columns | BR-008 |

### Column Schema (Post-Change)

16 columns: INVOICE_ID, INVOICE_NUMBER, VENDOR_ID, VENDOR_NAME, INVOICE_DATE, DUE_DATE, INVOICE_AMOUNT, CURRENCY_CODE, PAYMENT_TERMS, PO_NUMBER, LINE_DESCRIPTION, GL_ACCOUNT, COST_CENTER, APPROVAL_STATUS, CREATED_AT, SOURCE_SYSTEM.

### Verification Results

| Check | Result |
|-------|--------|
| Record counts | SAP=15, ORACLE=15, BAAN=10, WORKDAY=10 (total=50) |
| APPROVAL_STATUS values | APPROVED, PENDING only |
| Baan duplicates | 0 |
| Removed columns absent | Confirmed (16 columns) |
