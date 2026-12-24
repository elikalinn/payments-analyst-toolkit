-- Task 5. Peak hours
-- "At which three hours of the day, Dubai time, do we approve the most purchases?"
-- Expected: 3 rows: dubai_hour, approved.
-- Check: first row, dubai_hour = 19.

SELECT strftime('%H', ts_utc, '+4 hours') AS dubai_hour,
       COUNT(*) AS approved
FROM authorisations
WHERE mti = '0100' AND processing_code = '00' AND response_code = '00'
GROUP BY dubai_hour
ORDER BY approved DESC, dubai_hour
LIMIT 3;
