-- Task 7. Merchants who did not trade
-- "Which merchants had no card activity at all in the period?"
-- Expected: 3 rows: merchant_id, name, onboarded_on, terminals.
-- Check: first row, merchant_id = M056.

SELECT m.merchant_id, m.name, m.onboarded_on,
       COUNT(DISTINCT t.terminal_id) AS terminals
FROM merchants m
LEFT JOIN terminals t ON t.merchant_id = m.merchant_id
LEFT JOIN authorisations a ON a.terminal_id = t.terminal_id
GROUP BY m.merchant_id, m.name, m.onboarded_on
HAVING COUNT(a.auth_id) = 0
ORDER BY m.merchant_id;
