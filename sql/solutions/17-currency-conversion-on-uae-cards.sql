-- Task 17. Currency conversion on UAE cards
-- "Did any till offer dynamic currency conversion to a UAE-issued card?"
-- Expected: 5 rows: auth_id, merchant, dubai_time, masked_pan, network, currency, cardholder_amount,
-- merchant_amount_aed.
-- Check: first row, auth_id = 759.

SELECT a.auth_id, m.name AS merchant, datetime(a.ts_utc, '+4 hours') AS dubai_time,
       a.masked_pan, a.network, a.currency,
       ROUND(a.amount / 100.0, 2) AS cardholder_amount,
       ROUND(a.amount_aed / 100.0, 2) AS merchant_amount_aed
FROM authorisations a
JOIN terminals t ON t.terminal_id = a.terminal_id
JOIN merchants m ON m.merchant_id = t.merchant_id
WHERE a.mti = '0100'
  AND a.currency <> '784'
  AND a.issuer_country = 'ARE'
ORDER BY a.auth_id;
