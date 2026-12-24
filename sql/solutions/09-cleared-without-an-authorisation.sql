-- Task 9. Cleared without an authorisation
-- "Which purchases did we present to the networks without any authorisation behind them?"
-- Expected: 9 rows: clearing_id, merchant_id, terminal_id, network, clearing_date, amount_aed, rrn,
-- approval_code.
-- Check: first row, clearing_id = 501653.

SELECT p.clearing_id, p.merchant_id, p.terminal_id, p.network, p.clearing_date,
       ROUND(p.amount / 100.0, 2) AS amount_aed, p.rrn, p.approval_code
FROM presentments p
LEFT JOIN authorisations a ON a.auth_id = p.auth_id
WHERE p.processing_code = '00'
  AND a.auth_id IS NULL
ORDER BY p.clearing_id;
