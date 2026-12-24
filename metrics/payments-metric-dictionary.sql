-- 30 card payment metrics, SQLite 3.25 or later. elikalinn.com, 24 December 2026. Free to use with attribution.
-- Database: payments-sql-practice.sqlite from https://elikalinn.com/resources/sql-for-payments-analysts/ (all data invented).
-- 26 queries read its tables. A05, A06, I01 and I10 need systems it does not contain: they carry a small sample to replace.
-- The definitions are in payments-metric-dictionary.xlsx.

-- A01  Approval rate, first attempts
-- Result: first_attempts = 26,828; approved = 24,786; approval_rate_pct = 92.39
WITH req AS (
  SELECT response_code, ts_utc,
         LAG(response_code) OVER w AS prev_code,
         LAG(ts_utc)        OVER w AS prev_ts
  FROM authorisations
  WHERE mti = '0100' AND processing_code = '00'
    AND datetime(ts_utc, '+4 hours') >= '2026-11-01'
    AND datetime(ts_utc, '+4 hours') <  '2026-12-01'
  WINDOW w AS (PARTITION BY pan_token, terminal_id, amount ORDER BY ts_utc, auth_id)
)
SELECT COUNT(*) AS first_attempts,
       SUM(response_code = '00') AS approved,
       ROUND(100.0 * SUM(response_code = '00') / COUNT(*), 2) AS approval_rate_pct
FROM req
WHERE prev_code IS NULL
   OR prev_code = '00'
   OR julianday(ts_utc) - julianday(prev_ts) > 1;

-- A02  Approval rate, all requests
-- Result: requests = 26,828; approved = 24,786; approval_rate_pct = 92.39
SELECT COUNT(*) AS requests,
       SUM(response_code = '00') AS approved,
       ROUND(100.0 * SUM(response_code = '00') / COUNT(*), 2) AS approval_rate_pct
FROM authorisations
WHERE mti = '0100' AND processing_code = '00'
  AND datetime(ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(ts_utc, '+4 hours') <  '2026-12-01';

-- A03  Declines by who can act
-- Result: 1 customer or card details | 883 | 3.29
--         2 customer's bank | 787 | 2.93
--         3 no answer or system error | 103 | 0.38
--         4 acquirer or merchant set-up | 269 | 1.0
SELECT CASE
         WHEN response_code IN ('51', '54', '55', '14', 'N7')  THEN '1 customer or card details'
         WHEN response_code IN ('05', '57', '61', '62', '65')  THEN '2 customer''s bank'
         WHEN response_code IN ('91', '96')                    THEN '3 no answer or system error'
         WHEN response_code IN ('30', '1A')                    THEN '4 acquirer or merchant set-up'
         ELSE '5 not mapped' END AS who_can_act,
       COUNT(*) AS declines,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM authorisations
                                 WHERE mti = '0100' AND processing_code = '00'
                                   AND datetime(ts_utc, '+4 hours') >= '2026-11-01'
                                   AND datetime(ts_utc, '+4 hours') <  '2026-12-01'), 2) AS per_100_requests
FROM authorisations
WHERE mti = '0100' AND processing_code = '00' AND response_code <> '00'
  AND datetime(ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(ts_utc, '+4 hours') <  '2026-12-01'
GROUP BY who_can_act
ORDER BY who_can_act;

-- A04  No-answer rate
-- Result: requests = 26,828; no_answer = 103; no_answer_rate_pct = 0.38
SELECT COUNT(*) AS requests,
       SUM(response_code IN ('91', '96')) AS no_answer,
       ROUND(100.0 * SUM(response_code IN ('91', '96')) / COUNT(*), 2) AS no_answer_rate_pct
FROM authorisations
WHERE mti = '0100' AND processing_code = '00'
  AND datetime(ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(ts_utc, '+4 hours') <  '2026-12-01';

-- A05  Response time, 95th percentile
-- Result: p95_ms = 1,480; average_ms = 933.0
WITH host_log(ms) AS (   -- replace this sample with your host log
  VALUES (640),(655),(661),(670),(688),(702),(711),(715),(724),(730),
         (742),(751),(760),(778),(790),(815),(842),(905),(1480),(3900)
), ranked AS (
  SELECT ms, ROW_NUMBER() OVER (ORDER BY ms) AS rn, COUNT(*) OVER () AS n
  FROM host_log
)
SELECT MIN(ms) AS p95_ms,
       (SELECT ROUND(AVG(ms)) FROM host_log) AS average_ms
FROM ranked
WHERE rn >= 0.95 * n;

-- A06  Terminal availability
-- Result: online_min = 26,486; trading_min = 28,800; availability_pct = 91.97
WITH tms_log(terminal_id, trading_min, online_min) AS (   -- replace with your terminal log
  VALUES ('T1', 5400, 5391), ('T2', 5400, 5400), ('T3', 5400, 3110),
         ('T4', 6300, 6285), ('T5', 6300, 6300)
)
SELECT SUM(online_min) AS online_min,
       SUM(trading_min) AS trading_min,
       ROUND(100.0 * SUM(online_min) / SUM(trading_min), 2) AS availability_pct
FROM tms_log;

-- A07  Silent terminals
-- Result: installed = 137; silent = 2; silent_pct = 1.5
SELECT COUNT(*) AS installed,
       SUM(a.terminal_id IS NULL) AS silent,
       ROUND(100.0 * SUM(a.terminal_id IS NULL) / COUNT(*), 1) AS silent_pct
FROM terminals t
LEFT JOIN (SELECT DISTINCT terminal_id FROM authorisations
           WHERE datetime(ts_utc, '+4 hours') >= '2026-11-01'
             AND datetime(ts_utc, '+4 hours') <  '2026-12-01') a ON a.terminal_id = t.terminal_id
WHERE t.model <> 'ECOM'
  AND t.installed_on < '2026-11-01';

-- A08  Fallback rate
-- Result: at_terminals = 24,017; stripe = 423; fallback_rate_pct = 1.76
SELECT COUNT(*) AS at_terminals,
       SUM(entry_mode = 'magstripe') AS stripe,
       ROUND(100.0 * SUM(entry_mode = 'magstripe') / COUNT(*), 2) AS fallback_rate_pct
FROM authorisations
WHERE mti = '0100' AND processing_code = '00' AND entry_mode <> 'ecom'
  AND datetime(ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(ts_utc, '+4 hours') <  '2026-12-01';

-- A09  Approved payments
-- Result: approved_payments = 24,786
SELECT COUNT(*) AS approved_payments
FROM authorisations
WHERE mti = '0100' AND processing_code = '00' AND response_code = '00'
  AND datetime(ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(ts_utc, '+4 hours') <  '2026-12-01';

-- A10  Sales value
-- Result: sales = 24,598; sales_aed = 8,695,023.94
SELECT COUNT(*) AS sales,
       ROUND(SUM(amount) / 100.0, 2) AS sales_aed
FROM presentments
WHERE processing_code = '00'
  AND clearing_date BETWEEN '2026-11-01' AND '2026-11-30';

-- A11  Average ticket
-- Result: online | 2,493 | 619.68
--         terminal | 22,105 | 323.46
SELECT CASE WHEN entry_mode = 'ecom' THEN 'online' ELSE 'terminal' END AS channel,
       COUNT(*) AS sales,
       ROUND(SUM(amount) / 100.0 / COUNT(*), 2) AS average_ticket_aed
FROM presentments
WHERE processing_code = '00'
  AND clearing_date BETWEEN '2026-11-01' AND '2026-11-30'
GROUP BY channel
ORDER BY channel;

-- A12  Active merchants
-- Result: signed = 60; active = 57; active_pct = 95.0
SELECT COUNT(*) AS signed,
       SUM(p.merchant_id IS NOT NULL) AS active,
       ROUND(100.0 * SUM(p.merchant_id IS NOT NULL) / COUNT(*), 1) AS active_pct
FROM merchants m
LEFT JOIN (SELECT DISTINCT merchant_id FROM presentments
           WHERE processing_code = '00'
             AND clearing_date BETWEEN '2026-11-01' AND '2026-11-30') p ON p.merchant_id = m.merchant_id
WHERE m.onboarded_on <= '2026-11-30';

-- A13  Jaywan routing share
-- Result: jaywan_card_requests = 4,662; sent_to_jaywan = 4,631; routing_share_pct = 99.34
SELECT COUNT(*) AS jaywan_card_requests,
       SUM(a.network = 'Jaywan') AS sent_to_jaywan,
       ROUND(100.0 * SUM(a.network = 'Jaywan') / COUNT(*), 2) AS routing_share_pct
FROM authorisations a
JOIN card_ranges c ON c.bin6 = a.bin6
WHERE c.is_jaywan = 1
  AND a.mti = '0100' AND a.processing_code = '00'
  AND datetime(a.ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(a.ts_utc, '+4 hours') <  '2026-12-01';

-- A14  Approved, not cleared
-- Result: approved = 24,664; not_cleared = 23; not_cleared_aed = 6,643.33
SELECT COUNT(*) AS approved,
       SUM(p.auth_id IS NULL) AS not_cleared,
       ROUND(SUM(CASE WHEN p.auth_id IS NULL THEN a.amount_aed ELSE 0 END) / 100.0, 2) AS not_cleared_aed
FROM authorisations a
LEFT JOIN (SELECT DISTINCT auth_id FROM presentments WHERE auth_id IS NOT NULL) p ON p.auth_id = a.auth_id
LEFT JOIN (SELECT DISTINCT original_auth_id FROM authorisations WHERE mti = '0400') r ON r.original_auth_id = a.auth_id
WHERE a.mti = '0100' AND a.processing_code = '00' AND a.response_code = '00'
  AND r.original_auth_id IS NULL
  AND date(a.ts_utc, '+4 hours') <= date('2026-12-07', '-3 days');

-- A15  Settlement difference
-- Result: settlement_days = 23; days_with_difference = 2; net_difference_aed = 0.0; absolute_difference_aed = 2,178.68
WITH d AS (
  SELECT settlement_date, SUM(s) - SUM(p) AS diff
  FROM (SELECT settlement_date, gross AS s, 0 AS p FROM scheme_settlement
        UNION ALL
        SELECT settlement_date, 0, gross FROM merchant_payouts)
  GROUP BY settlement_date
)
SELECT COUNT(*) AS settlement_days,
       SUM(diff <> 0) AS days_with_difference,
       ROUND(SUM(diff) / 100.0, 2) AS net_difference_aed,
       ROUND(SUM(ABS(diff)) / 100.0, 2) AS absolute_difference_aed
FROM d;

-- A16  Payouts on time
-- Result: payouts_due = 1,268; on_time = 1,268; on_time_pct = 100.0
WITH RECURSIVE cal(d) AS (
  SELECT '2026-11-01' UNION ALL SELECT date(d, '+1 day') FROM cal WHERE d < '2026-12-31'
), business_day AS (
  SELECT d FROM cal
  WHERE strftime('%w', d) NOT IN ('0', '6')
    AND d NOT IN ('2026-12-02', '2026-12-03')          -- UAE public holidays
), due AS (
  SELECT p.payout_id, p.payout_date,
         CASE m.settlement_cycle
           WHEN 'S+0' THEN p.settlement_date
           ELSE (SELECT MIN(d) FROM business_day WHERE d > p.settlement_date) END AS due_date
  FROM merchant_payouts p
  JOIN merchants m ON m.merchant_id = p.merchant_id
)
SELECT COUNT(*) AS payouts_due,
       SUM(payout_date <= due_date) AS on_time,
       ROUND(100.0 * SUM(payout_date <= due_date) / COUNT(*), 2) AS on_time_pct
FROM due;

-- A17  Refund rate
-- Result: refunds_aed = 45,227.53; sales_aed = 8,695,023.94; refund_rate_pct = 0.52
SELECT ROUND(SUM(CASE WHEN processing_code = '20' THEN amount ELSE 0 END) / 100.0, 2) AS refunds_aed,
       ROUND(SUM(CASE WHEN processing_code = '00' THEN amount ELSE 0 END) / 100.0, 2) AS sales_aed,
       ROUND(100.0 * SUM(CASE WHEN processing_code = '20' THEN amount ELSE 0 END)
                   / SUM(CASE WHEN processing_code = '00' THEN amount ELSE 0 END), 2) AS refund_rate_pct
FROM presentments
WHERE clearing_date BETWEEN '2026-11-01' AND '2026-11-30';

-- A18  Dispute ratio
-- Result: disputes = 42; sales = 24,598; per_10000_sales = 17.1
SELECT (SELECT COUNT(*) FROM disputes
        WHERE opened_on BETWEEN '2026-11-01' AND '2026-11-30') AS disputes,
       COUNT(*) AS sales,
       ROUND(10000.0 * (SELECT COUNT(*) FROM disputes
                        WHERE opened_on BETWEEN '2026-11-01' AND '2026-11-30') / COUNT(*), 1) AS per_10000_sales
FROM presentments
WHERE processing_code = '00'
  AND clearing_date BETWEEN '2026-11-01' AND '2026-11-30';

-- A19  Open disputes by deadline
-- Result: 2 within 7 days | 5 | 2,470.77
--         3 later | 31 | 12,326.64
--         4 no deadline recorded | 4 | 595.47
SELECT CASE WHEN due_by IS NULL             THEN '4 no deadline recorded'
            WHEN due_by <  '2026-12-07'     THEN '1 overdue'
            WHEN due_by <= '2026-12-14'     THEN '2 within 7 days'
            ELSE '3 later' END AS answer_due,
       COUNT(*) AS open_cases,
       ROUND(SUM(amount) / 100.0, 2) AS amount_aed
FROM disputes
WHERE outcome = 'open'
GROUP BY answer_due
ORDER BY answer_due;

-- A20  Net margin on sales
-- Result: sales = 9,333; sales_aed = 1,781,217.07; margin_aed = 15,129.51; margin_bps = 84.9
SELECT COUNT(*) AS sales,
       ROUND(SUM(p.amount) / 100.0, 2) AS sales_aed,
       ROUND(SUM(p.amount * m.msc_rate_bp / 10000.0 - p.interchange - p.scheme_fee) / 100.0, 2) AS margin_aed,
       ROUND(10000.0 * SUM(p.amount * m.msc_rate_bp / 10000.0 - p.interchange - p.scheme_fee) / SUM(p.amount), 1) AS margin_bps
FROM presentments p
JOIN merchants m ON m.merchant_id = p.merchant_id
WHERE p.processing_code = '00'
  AND m.pricing_model = 'blended'
  AND p.interchange IS NOT NULL;

-- I01  Activation rate
-- Result: delivered_in_october = 8; activated_in_30_days = 6; activation_rate_pct = 75.0
WITH cards(card_id, delivered_on, activated_on) AS (   -- replace with your card file
  VALUES (1, '2026-10-02', '2026-10-02'), (2, '2026-10-05', '2026-10-19'), (3, '2026-10-07', NULL),
         (4, '2026-10-12', '2026-11-20'), (5, '2026-10-15', '2026-10-16'), (6, '2026-10-20', '2026-10-28'),
         (7, '2026-10-28', '2026-11-03'), (8, '2026-10-30', '2026-10-30'), (9, '2026-11-02', '2026-11-04')
)
SELECT COUNT(*) AS delivered_in_october,
       SUM(COALESCE(julianday(activated_on) - julianday(delivered_on) <= 30, 0)) AS activated_in_30_days,
       ROUND(100.0 * SUM(COALESCE(julianday(activated_on) - julianday(delivered_on) <= 30, 0)) / COUNT(*), 1) AS activation_rate_pct
FROM cards
WHERE delivered_on BETWEEN '2026-10-01' AND '2026-10-31';

-- I02  Active cards
-- Result: credit | 3,149
--         premium debit | 1,848
--         prepaid | 804
--         standard debit | 5,353
SELECT c.product, COUNT(DISTINCT a.pan_token) AS active_cards
FROM authorisations a
JOIN card_ranges c ON c.bin6 = a.bin6
WHERE c.issuer_country = 'ARE'
  AND a.mti = '0100' AND a.processing_code = '00' AND a.response_code = '00'
  AND datetime(a.ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(a.ts_utc, '+4 hours') <  '2026-12-01'
GROUP BY c.product
ORDER BY c.product;

-- I03  Spend per active card
-- Result: credit | 549.44
--         premium debit | 549.57
--         prepaid | 637.49
--         standard debit | 590.17
SELECT c.product,
       ROUND(SUM(a.amount_aed) / 100.0 / COUNT(DISTINCT a.pan_token), 2) AS spend_per_active_card_aed
FROM authorisations a
JOIN card_ranges c ON c.bin6 = a.bin6
WHERE c.issuer_country = 'ARE'
  AND a.mti = '0100' AND a.processing_code = '00' AND a.response_code = '00'
  AND datetime(a.ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(a.ts_utc, '+4 hours') <  '2026-12-01'
GROUP BY c.product
ORDER BY c.product;

-- I04  Purchases per active card
-- Result: credit | 1.77
--         premium debit | 1.76
--         prepaid | 1.83
--         standard debit | 1.76
SELECT c.product,
       ROUND(1.0 * COUNT(*) / COUNT(DISTINCT a.pan_token), 2) AS purchases_per_active_card
FROM authorisations a
JOIN card_ranges c ON c.bin6 = a.bin6
WHERE c.issuer_country = 'ARE'
  AND a.mti = '0100' AND a.processing_code = '00' AND a.response_code = '00'
  AND datetime(a.ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(a.ts_utc, '+4 hours') <  '2026-12-01'
GROUP BY c.product
ORDER BY c.product;

-- I05  Issuer approval rate
-- Result: credit | 5,929 | 94.11
--         premium debit | 3,444 | 94.6
--         prepaid | 1,579 | 93.29
--         standard debit | 9,979 | 94.2
SELECT c.product,
       COUNT(*) AS reached_issuer,
       ROUND(100.0 * SUM(a.response_code = '00') / COUNT(*), 2) AS approval_rate_pct
FROM authorisations a
JOIN card_ranges c ON c.bin6 = a.bin6
WHERE c.issuer_country = 'ARE'
  AND a.mti = '0100' AND a.processing_code = '00'
  AND a.response_code NOT IN ('15', '30', '92')
  AND datetime(a.ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(a.ts_utc, '+4 hours') <  '2026-12-01'
GROUP BY c.product
ORDER BY c.product;

-- I06  Unexplained declines
-- Result: declines = 1,220; code_05 = 419; code_05_pct = 34.3
SELECT COUNT(*) AS declines,
       SUM(a.response_code = '05') AS code_05,
       ROUND(100.0 * SUM(a.response_code = '05') / COUNT(*), 1) AS code_05_pct
FROM authorisations a
JOIN card_ranges c ON c.bin6 = a.bin6
WHERE c.issuer_country = 'ARE'
  AND a.mti = '0100' AND a.processing_code = '00'
  AND a.response_code NOT IN ('00', '15', '30', '92')
  AND datetime(a.ts_utc, '+4 hours') >= '2026-11-01'
  AND datetime(a.ts_utc, '+4 hours') <  '2026-12-01';

-- I07  Interchange yield
-- Result: premium debit | 7,895.19 | 0.777
--         prepaid | 3,924.72 | 0.767
--         standard debit | 19,708.95 | 0.626
SELECT c.product,
       ROUND(SUM(p.interchange) / 100.0, 2) AS interchange_aed,
       ROUND(100.0 * SUM(p.interchange) / SUM(p.amount), 3) AS yield_pct
FROM presentments p
JOIN card_ranges c ON c.bin6 = p.bin6
WHERE c.issuer_country = 'ARE'
  AND p.processing_code = '00'
  AND p.interchange IS NOT NULL
GROUP BY c.product
ORDER BY c.product;

-- I08  Fraud rate
-- Result: fraud_aed = 575.1; purchases_aed = 6,376,233.22; fraud_bps = 0.9
-- fraud disputes stand in for the issuer's own fraud reports
SELECT ROUND(SUM(CASE WHEN d.reason_code IN ('10.3', '10.4', '4837') THEN p.amount ELSE 0 END) / 100.0, 2) AS fraud_aed,
       ROUND(SUM(p.amount) / 100.0, 2) AS purchases_aed,
       ROUND(10000.0 * SUM(CASE WHEN d.reason_code IN ('10.3', '10.4', '4837') THEN p.amount ELSE 0 END)
                     / SUM(p.amount), 2) AS fraud_bps
FROM presentments p
JOIN card_ranges c ON c.bin6 = p.bin6
LEFT JOIN disputes d ON d.clearing_id = p.clearing_id
WHERE c.issuer_country = 'ARE'
  AND p.processing_code = '00'
  AND p.clearing_date BETWEEN '2026-11-01' AND '2026-11-30';

-- I09  Holds nobody closed
-- Result: open_holds = 16; blocked_aed = 4,398.36; oldest = 2026-11-03
SELECT COUNT(*) AS open_holds,
       ROUND(SUM(a.amount_aed) / 100.0, 2) AS blocked_aed,
       MIN(date(a.ts_utc, '+4 hours')) AS oldest
FROM authorisations a
JOIN card_ranges c ON c.bin6 = a.bin6
LEFT JOIN (SELECT DISTINCT auth_id FROM presentments WHERE auth_id IS NOT NULL) p ON p.auth_id = a.auth_id
LEFT JOIN (SELECT DISTINCT original_auth_id FROM authorisations WHERE mti = '0400') r ON r.original_auth_id = a.auth_id
WHERE c.issuer_country = 'ARE'
  AND a.mti = '0100' AND a.processing_code = '00' AND a.response_code = '00'
  AND date(a.ts_utc, '+4 hours') <= date('2026-12-07', '-7 days')
  AND p.auth_id IS NULL
  AND r.original_auth_id IS NULL;

-- I10  Unauthorised payments reimbursed in time
-- Result: cases_past_day_30 = 5; in_time = 3; late_cases = C3,C4
WITH claims(claim_id, reported_on, settled_on) AS (   -- replace with your claims file
  VALUES ('C1', '2026-10-05', '2026-10-21'), ('C2', '2026-10-08', '2026-11-07'), ('C3', '2026-10-11', '2026-11-13'),
         ('C4', '2026-10-19', NULL), ('C5', '2026-10-26', '2026-11-02'), ('C6', '2026-11-25', NULL)
)
SELECT COUNT(*) AS cases_past_day_30,
       SUM(COALESCE(julianday(settled_on) - julianday(reported_on) <= 30, 0)) AS in_time,
       GROUP_CONCAT(CASE WHEN COALESCE(julianday(settled_on) - julianday(reported_on) <= 30, 0) = 0 THEN claim_id END) AS late_cases
FROM claims
WHERE date(reported_on, '+30 days') < '2026-12-07';
