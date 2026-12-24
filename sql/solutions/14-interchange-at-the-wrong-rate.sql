-- Task 14. Interchange at the wrong rate
-- "Recompute interchange under the CBUAE notice for UAE debit and prepaid purchases. Where does what
-- we paid differ?"
-- Expected: 8 rows: clearing_id, merchant_id, mcc, product, entry_mode, amount_aed, charged_fils,
-- expected_fils.
-- Check: first row, clearing_id = 500455.

WITH priced AS (
  SELECT p.clearing_id, p.merchant_id, m.mcc, c.product, p.entry_mode, p.amount, p.interchange,
         COALESCE(a.rate_bp, b.rate_bp) AS rate_bp,
         COALESCE(a.cap_fils, b.cap_fils) AS cap_fils,
         a.fixed_fils
  FROM presentments p
  JOIN merchants m ON m.merchant_id = p.merchant_id
  JOIN card_ranges c ON c.bin6 = p.bin6
  LEFT JOIN interchange_rules a ON a.section = 'A' AND a.mcc = m.mcc
  LEFT JOIN interchange_rules b ON b.section = 'B' AND b.product = c.product
        AND b.channel = CASE WHEN p.entry_mode = 'ecom' THEN 'ecom' ELSE 'pos' END
  WHERE p.processing_code = '00'
    AND c.issuer_country = 'ARE'
    AND c.product <> 'credit'
)
SELECT clearing_id, merchant_id, mcc, product, entry_mode,
       ROUND(amount / 100.0, 2) AS amount_aed,
       interchange AS charged_fils,
       COALESCE(fixed_fils, MIN(cap_fils, (amount * rate_bp + 5000) / 10000)) AS expected_fils
FROM priced
WHERE interchange IS NOT COALESCE(fixed_fils, MIN(cap_fils, (amount * rate_bp + 5000) / 10000))
ORDER BY clearing_id;
