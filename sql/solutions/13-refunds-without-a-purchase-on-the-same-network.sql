-- Task 13. Refunds without a purchase on the same network
-- "Which refunds have no earlier purchase by the same card, at the same merchant, on the same
-- network?"
-- Expected: 6 rows: clearing_id, merchant_id, pan_token, network, clearing_date, refund_aed,
-- purchase_networks.
-- Check: first row, clearing_id = 502796.

SELECT r.clearing_id, r.merchant_id, r.pan_token, r.network, r.clearing_date,
       ROUND(r.amount / 100.0, 2) AS refund_aed,
       (SELECT GROUP_CONCAT(DISTINCT p2.network) FROM presentments p2
         WHERE p2.pan_token = r.pan_token AND p2.merchant_id = r.merchant_id
           AND p2.processing_code = '00') AS purchase_networks
FROM presentments r
WHERE r.processing_code = '20'
  AND NOT EXISTS (SELECT 1 FROM presentments p
                  WHERE p.processing_code = '00'
                    AND p.pan_token = r.pan_token
                    AND p.merchant_id = r.merchant_id
                    AND p.network = r.network
                    AND p.clearing_date <= r.clearing_date)
ORDER BY r.clearing_id;
