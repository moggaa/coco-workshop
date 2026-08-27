-- Proof query: record count by source system
-- Rerun after any pipeline change to verify integration state
SELECT
    SOURCE_SYSTEM,
    COUNT(*) AS RECORD_COUNT
FROM COCO_WORKSHOP.PIPELINE_LAB.SILVER_AP_INVOICES
GROUP BY SOURCE_SYSTEM
ORDER BY SOURCE_SYSTEM;
