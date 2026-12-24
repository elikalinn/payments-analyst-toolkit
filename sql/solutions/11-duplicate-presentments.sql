-- Task 11. Duplicate presentments
-- "Did we present any authorisation more than once? How much did we overcharge?"
-- Expected: 12 rows: auth_id, copies, first_clearing_id, second_clearing_id, overcharged_aed.
-- Check: first row, auth_id = 1793.

SELECT auth_id,
       COUNT(*) AS copies,
       MIN(clearing_id) AS first_clearing_id,
       MAX(clearing_id) AS second_clearing_id,
       ROUND((COUNT(*) - 1) * MAX(amount) / 100.0, 2) AS overcharged_aed
FROM presentments
WHERE auth_id IS NOT NULL
GROUP BY auth_id
HAVING COUNT(*) > 1
ORDER BY auth_id;
