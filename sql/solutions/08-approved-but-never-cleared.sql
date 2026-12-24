-- Task 8. Approved but never cleared
-- "Find approved purchases that were never presented to the network, are not reversed, and are at
-- least three days old on 7 December."
-- Expected: 23 rows: auth_id, terminal_id, dubai_time, network, amount_aed, approval_code.
-- Check: first row, auth_id = 1657.

SELECT a.auth_id, a.terminal_id, datetime(a.ts_utc, '+4 hours') AS dubai_time,
       a.network, ROUND(a.amount_aed / 100.0, 2) AS amount_aed, a.approval_code
FROM authorisations a
LEFT JOIN presentments p ON p.auth_id = a.auth_id
LEFT JOIN authorisations r ON r.original_auth_id = a.auth_id AND r.mti = '0400'
WHERE a.mti = '0100'
  AND a.processing_code = '00'
  AND a.response_code = '00'
  AND p.clearing_id IS NULL
  AND r.auth_id IS NULL
  AND date(a.ts_utc, '+4 hours') <= date('2026-12-07', '-3 days')
ORDER BY a.auth_id;
