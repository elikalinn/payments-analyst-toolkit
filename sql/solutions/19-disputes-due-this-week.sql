-- Task 19. Disputes due this week
-- "Which open disputes must we answer by 14 December, and which have no deadline in our system?"
-- Expected: 9 rows: dispute_id, network, reason_code, stage, stage_date, due_by, amount_aed, status.
-- Check: first row, dispute_id = D0003.

SELECT d.dispute_id, d.network, d.reason_code, d.stage, d.stage_date, d.due_by,
       ROUND(d.amount / 100.0, 2) AS amount_aed,
       CASE WHEN d.due_by IS NULL THEN 'no deadline in data'
            WHEN d.due_by < '2026-12-07' THEN 'overdue'
            ELSE 'due this week' END AS status
FROM disputes d
WHERE d.outcome = 'open'
  AND (d.due_by IS NULL OR d.due_by <= date('2026-12-07', '+7 days'))
ORDER BY d.due_by IS NULL, d.due_by, d.dispute_id;
