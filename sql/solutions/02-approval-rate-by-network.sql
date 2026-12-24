-- Task 2. Approval rate by network
-- "Is any network approving noticeably less than the others?"
-- Expected: 3 rows: network, requests, approved, approval_rate_pct, highest rate first.
-- Check: first row, network = Jaywan.

SELECT network,
       COUNT(*) AS requests,
       SUM(response_code = '00') AS approved,
       ROUND(100.0 * SUM(response_code = '00') / COUNT(*), 2) AS approval_rate_pct
FROM authorisations
WHERE mti = '0100' AND processing_code = '00'
GROUP BY network
ORDER BY approval_rate_pct DESC, network;
