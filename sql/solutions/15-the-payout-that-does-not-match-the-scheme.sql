-- Task 15. The payout that does not match the scheme
-- "Finance says merchant payouts and scheme settlement do not agree on two days. Which days, and by
-- how much?"
-- Expected: 2 rows: settlement_date, scheme_gross_aed, payout_gross_aed, difference_aed.
-- Check: first row, difference_aed = 1089.34.

SELECT settlement_date,
       ROUND(SUM(scheme_gross) / 100.0, 2) AS scheme_gross_aed,
       ROUND(SUM(payout_gross) / 100.0, 2) AS payout_gross_aed,
       ROUND((SUM(payout_gross) - SUM(scheme_gross)) / 100.0, 2) AS difference_aed
FROM (SELECT settlement_date, gross AS scheme_gross, 0 AS payout_gross FROM scheme_settlement
      UNION ALL
      SELECT settlement_date, 0, gross FROM merchant_payouts)
GROUP BY settlement_date
HAVING SUM(scheme_gross) <> SUM(payout_gross)
ORDER BY settlement_date;
