-- Task 1. November, counted in Dubai time
-- "How many purchase requests did we receive in November, how many did we approve, and what is the
-- approval rate? November means Dubai time."
-- Expected: 1 row: requests, approved, approval_rate_pct.
-- Check: first row, approved = 24786.

SELECT COUNT(*) AS requests,
       SUM(response_code = '00') AS approved,
       ROUND(100.0 * SUM(response_code = '00') / COUNT(*), 2) AS approval_rate_pct
FROM authorisations
WHERE mti = '0100'
  AND processing_code = '00'
  AND datetime(ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(ts_utc, '+4 hours') <  '2026-12-01';
