-- Task 3. How customers pay
-- "How much of our approved purchase value comes by chip, by tap, online and by magnetic stripe?"
-- Expected: 4 rows: entry_mode, approved, amount_aed, share_pct, by value.
-- Check: first row, entry_mode = chip.

SELECT entry_mode,
       COUNT(*) AS approved,
       ROUND(SUM(amount_aed) / 100.0, 2) AS amount_aed,
       ROUND(100.0 * SUM(amount_aed) / (SELECT SUM(amount_aed) FROM authorisations
                                        WHERE mti = '0100' AND processing_code = '00' AND response_code = '00'), 1) AS share_pct
FROM authorisations
WHERE mti = '0100' AND processing_code = '00' AND response_code = '00'
GROUP BY entry_mode
ORDER BY amount_aed DESC;
