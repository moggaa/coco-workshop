# Open Questions & Assumptions

Items requiring engineering review before production promotion.

## Open Questions (Unresolved)

| # | Question | Context | Owner | Deadline |
|---|----------|---------|-------|----------|
| 1 | Normalize PAYMENT_TERMS at Silver or Gold? | SAP=NET30, Oracle=N30, Baan=N30, Workday=Net 30. Current: as-is at Silver. | Sarah Chen + David Kim | TBD |
| 2 | Baan COST_CENTER format change (BC-XX → BC-XXX) — accept both? | Jan 2025 format change. Historical data has old format. | Karen van der Berg | TBD |
| 3 | Cross-source duplicate detection needed? | BR-003 dedup applies to Baan only. Same invoice across sources is not detected. | Engineering | TBD |
| 4 | Workday DPA-2025-0041 legal signoff? | Data accessible in dev; production approval pending. | Legal / Jennifer Okafor | June 2025 |

## Assumptions Made (Implicit Decisions)

| # | Assumption | Risk | Mitigation |
|---|-----------|------|------------|
| 1 | Unmapped Oracle STATUS values default to PENDING | Silent misclassification if new statuses appear | Add data quality check on source STATUS cardinality |
| 2 | Baan dedup scoped to Baan branch only | Cross-source duplicates not caught | Profile INVOICE_NUMBER uniqueness across all sources |
| 3 | PAYMENT_TERMS stored as-is (no transformation) | Gold layer must handle 4 different formats | Document Gold normalization requirement |
| 4 | GL_ACCOUNT stored as-is per source format | Cannot aggregate across sources without CoA mapping | Phase 2 (Q4 2025) per BR-006 |
| 5 | Baan timestamps already UTC (per Karen) | If wrong, CREATED_AT will be offset by 1-2 hours | Validate sample timestamps against known invoice dates |
