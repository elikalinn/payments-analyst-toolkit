-- Task 20. Dispute rate by merchant
-- "Which five merchants have the highest share of purchases disputed?"
-- Expected: 5 rows: merchant_id, name, purchases, disputes, dispute_rate_pct, disputed_aed.
-- Check: first row, merchant_id = M021.

WITH sales AS (
  SELECT merchant_id, COUNT(*) AS purchases
  FROM presentments
  WHERE processing_code = '00'
  GROUP BY merchant_id
), dsp AS (
  SELECT p.merchant_id, COUNT(*) AS disputes, SUM(d.amount) AS disputed
  FROM disputes d
  JOIN presentments p ON p.clearing_id = d.clearing_id
  GROUP BY p.merchant_id
)
SELECT m.merchant_id, m.name, s.purchases, d.disputes,
       ROUND(100.0 * d.disputes / s.purchases, 2) AS dispute_rate_pct,
       ROUND(d.disputed / 100.0, 2) AS disputed_aed
FROM dsp d
JOIN sales s ON s.merchant_id = d.merchant_id
JOIN merchants m ON m.merchant_id = d.merchant_id
ORDER BY dispute_rate_pct DESC, d.disputes DESC, m.merchant_id
LIMIT 5;
