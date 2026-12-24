-- Task 10. A model that started failing
-- "Did the approval rate of any terminal model and entry mode drop after 18 November?"
-- Expected: 7 rows: model, entry_mode, rate_before, rate_after, change_pp, largest drop first.
-- Check: first row, change_pp = -12.4.

SELECT t.model, a.entry_mode,
       ROUND(100.0 * AVG(CASE WHEN date(a.ts_utc, '+4 hours') <  '2026-11-18' THEN a.response_code = '00' END), 1) AS rate_before,
       ROUND(100.0 * AVG(CASE WHEN date(a.ts_utc, '+4 hours') >= '2026-11-18' THEN a.response_code = '00' END), 1) AS rate_after,
       ROUND(100.0 * AVG(CASE WHEN date(a.ts_utc, '+4 hours') >= '2026-11-18' THEN a.response_code = '00' END)
           - 100.0 * AVG(CASE WHEN date(a.ts_utc, '+4 hours') <  '2026-11-18' THEN a.response_code = '00' END), 1) AS change_pp
FROM authorisations a
JOIN terminals t ON t.terminal_id = a.terminal_id
WHERE a.mti = '0100' AND a.processing_code = '00'
GROUP BY t.model, a.entry_mode
HAVING COUNT(*) >= 500
ORDER BY change_pp, t.model, a.entry_mode;
