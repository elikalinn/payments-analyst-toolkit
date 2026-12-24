-- Task 12. Reversed, then cleared anyway
-- "Which approvals were reversed, yet still presented?"
-- Expected: 7 rows: auth_id, reversal_auth_id, clearing_id, clearing_date, amount_aed.
-- Check: first row, auth_id = 1898.

SELECT o.auth_id, r.auth_id AS reversal_auth_id, p.clearing_id, p.clearing_date,
       ROUND(p.amount / 100.0, 2) AS amount_aed
FROM authorisations o
JOIN authorisations r ON r.original_auth_id = o.auth_id AND r.mti = '0400' AND r.response_code = '00'
JOIN presentments p ON p.auth_id = o.auth_id
WHERE o.response_code = '00'
ORDER BY o.auth_id;
