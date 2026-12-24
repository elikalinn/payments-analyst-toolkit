-- Task 6. Turnover by emirate
-- "For each emirate: how many merchants and active terminals do we have, and what did they approve?"
-- Expected: 7 rows: emirate, merchants, active_terminals, approved, amount_aed, by value.
-- Check: first row, merchants = 32.

SELECT m.emirate,
       COUNT(DISTINCT m.merchant_id) AS merchants,
       COUNT(DISTINCT a.terminal_id) AS active_terminals,
       COUNT(*) AS approved,
       ROUND(SUM(a.amount_aed) / 100.0, 2) AS amount_aed
FROM authorisations a
JOIN terminals t ON t.terminal_id = a.terminal_id
JOIN merchants m ON m.merchant_id = t.merchant_id
WHERE a.mti = '0100' AND a.processing_code = '00' AND a.response_code = '00'
GROUP BY m.emirate
ORDER BY amount_aed DESC;
