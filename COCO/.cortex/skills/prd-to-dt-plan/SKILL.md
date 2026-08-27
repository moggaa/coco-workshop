---
name: prd-to-dt-plan
description: "Parse PRD/requirements files (CSV, XLSX) and produce a structured implementation plan for a target Dynamic Table. Use when: onboarding new sources, applying business rules from a PRD to an existing DT, planning Silver/Gold layer changes from requirements docs. Triggers: prd, requirements, onboard source, business rules to DT, plan from prd, apply requirements."
---

# PRD to Dynamic Table Plan

Convert product requirements documents into a structured, actionable implementation plan for a target Snowflake Dynamic Table.

## When to Use

- A new PRD, business rules doc, or source onboarding request arrives
- You need to understand what changes a requirements file implies for an existing DT
- You want a repeatable, auditable bridge between business requirements and pipeline code

## Inputs

| Parameter | Required | Description |
|-----------|----------|-------------|
| `prd_path` | Yes | Path to the requirements file (CSV or XLSX). Multiple files may be provided as comma-separated paths. |
| `target_dynamic_table` | Yes | Fully qualified DT name (e.g., `COCO_WORKSHOP.PIPELINE_LAB.SILVER_AP_INVOICES`) |

## Workflow

### Step 1: Load and Parse Requirements

**Actions:**
1. Read each file at `prd_path` using the Read tool (supports CSV and XLSX).
2. Identify columns/structure — requirements may be tabular (Rule ID, Category, Description) or free-form.
3. Extract every requirement row into a working set.

**⚠️ STOP**: Present a summary of what was loaded (file names, row counts, column headers) and confirm with user before analysis.

### Step 2: Inspect Target Dynamic Table

**Actions:**
1. Run `SELECT GET_DDL('DYNAMIC_TABLE', '<target_dynamic_table>')` to get the current definition.
2. Run `SELECT * FROM <target_dynamic_table> LIMIT 5` to understand current data shape.
3. Note current columns, source tables, refresh mode, and TARGET_LAG.

### Step 3: Classify Requirements

For each requirement, classify into one of:

| Category | Meaning |
|----------|---------|
| **NEW_SOURCE** | A new source system/table to UNION into the DT |
| **FIELD_CHANGE** | New column, column removal, or column transformation |
| **BUSINESS_RULE** | Logic change (status mapping, dedup, filtering, etc.) |
| **DOWNSTREAM_ONLY** | Affects Gold/reporting layer, not this DT |
| **INFORMATIONAL** | No code change needed (retention policy, timing notes) |

### Step 4: Produce Output

Generate the structured output (see Output section below). For each item:
- State the requirement ID and description
- State the concrete change needed (SQL snippet or DDL delta)
- Flag any assumptions or ambiguities as **OPEN QUESTIONS** — never silently assume

**⚠️ STOP**: Present the full plan for user review before any execution.

### Step 5 (Optional): Generate DDL

Only if the user requests execution:
1. Generate the `CREATE OR ALTER DYNAMIC TABLE` statement incorporating all approved changes.
2. Present for approval.
3. Execute only after explicit confirmation.

**⚠️ STOP**: Never execute DDL without user approval.

## Output Format

Always return the following sections in this exact structure:

```markdown
## PRD Impact Analysis: <target_dynamic_table>

### 1. New Source Systems

| Source | Platform | Region | Bronze Table | Status |
|--------|----------|--------|--------------|--------|
| (name) | (ERP)    | (region) | (table if known) | (approved/pending/blocked) |

> If none: "No new sources identified."

### 2. Field & Rule Changes (Silver Impact)

| Req ID | Category | Change Description | SQL Sketch |
|--------|----------|-------------------|------------|
| (id)   | (category) | (what changes)  | (brief SQL or pseudo-code) |

### 3. No Silver Impact (Downstream / Informational)

| Req ID | Reason | Notes |
|--------|--------|-------|
| (id)   | (why no Silver change) | (where it applies instead) |

### 4. Open Questions & Assumptions

| # | Question | Context | Owner/Deadline |
|---|----------|---------|----------------|
| 1 | (question) | (why it matters) | (who decides) |

> IMPORTANT: Never resolve ambiguity by assumption.
> If a requirement is unclear, it MUST appear here.

### 5. Suggested CREATE OR ALTER Statement

(Only if user requests. Otherwise state: "Ready to generate DDL on request.")
```

## Best Practices

1. **Never guess** — if a mapping, status value, or business rule is ambiguous, surface it as an open question.
2. **Preserve lineage** — always note which Req ID drives each change so the plan is auditable.
3. **Separate concerns** — clearly distinguish Silver-layer changes from Gold-layer or DMF/alerting concerns.
4. **Incremental delivery** — present the plan before generating DDL. Two approval gates, not one.
5. **Idempotent DDL** — always use `CREATE OR ALTER` for the target DT to avoid unnecessary reinitializations.
6. **XLSX support** — when reading XLSX files, use the Read tool which natively supports Excel format.

## Example Usage

**User prompt:**
```
$prd-to-dt-plan
prd_path: sample_business_requirements_source_onboarding.csv, sample_business_requirements_business_rules.csv
target_dynamic_table: COCO_WORKSHOP.PIPELINE_LAB.SILVER_AP_INVOICES
```

**Expected output (abbreviated):**

### 1. New Source Systems
| Source | Platform | Region | Bronze Table | Status |
|--------|----------|--------|--------------|--------|
| Baan IV | Infor Baan | EMEA | BRONZE_BAAN_AP_INVOICES | Approved |
| Workday FM | Workday | Americas | BRONZE_WORKDAY_AP_INVOICES | Pending (legal) |

### 2. Field & Rule Changes
| Req ID | Category | Change | SQL Sketch |
|--------|----------|--------|------------|
| BR-001 | BUSINESS_RULE | Normalize APPROVAL_STATUS | `CASE WHEN ... THEN 'APPROVED' ...` |
| BR-003 | BUSINESS_RULE | Dedup Baan on INVOICE_NUMBER | `QUALIFY ROW_NUMBER() OVER (...)` |
| BR-008 | FIELD_CHANGE | Drop COMPANY_CODE, SOURCE_DETAIL | Remove from SELECT |

### 4. Open Questions
| # | Question | Context |
|---|----------|---------|
| 1 | Normalize PAYMENT_TERMS at Silver or Gold? | BR-005, decision pending |

## Stopping Points Summary

- ✋ After Step 1: Confirm files loaded correctly
- ✋ After Step 4: Review plan before any DDL generation
- ✋ After Step 5: Approve DDL before execution
