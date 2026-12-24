-- Task 4. Why purchases are declined
-- "Give me the five most common decline reasons and their share of all declines."
-- Expected: 5 rows: response_code, declines, share_of_declines_pct.
-- Check: first row, declines = 634.

SELECT response_code,
       COUNT(*) AS declines,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_of_declines_pct
FROM authorisations
WHERE mti = '0100' AND processing_code = '00' AND response_code <> '00'
GROUP BY response_code
ORDER BY declines DESC, response_code
LIMIT 5;
