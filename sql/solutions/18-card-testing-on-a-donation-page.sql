-- Task 18. Card testing on a donation page
-- "Flag any merchant and hour, Dubai time, with 20 or more declined online attempts."
-- Expected: 1 row: merchant_id, name, dubai_hour, attempts, declines, cards, avg_amount_aed.
-- Check: first row, declines = 74.

SELECT m.merchant_id, m.name,
       strftime('%Y-%m-%d %H:00', a.ts_utc, '+4 hours') AS dubai_hour,
       COUNT(*) AS attempts,
       SUM(a.response_code <> '00') AS declines,
       COUNT(DISTINCT a.pan_token) AS cards,
       ROUND(AVG(a.amount_aed) / 100.0, 2) AS avg_amount_aed
FROM authorisations a
JOIN terminals t ON t.terminal_id = a.terminal_id
JOIN merchants m ON m.merchant_id = t.merchant_id
WHERE a.mti = '0100' AND a.entry_mode = 'ecom'
GROUP BY m.merchant_id, m.name, dubai_hour
HAVING SUM(a.response_code <> '00') >= 20
ORDER BY declines DESC;
