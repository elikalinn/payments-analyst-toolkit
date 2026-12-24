# Tasks

The solutions use the SQLite dialect and need version 3.25 or later. Amounts are integers in minor units, and times ending in `_utc` are UTC: Dubai is four hours ahead. The columns are described in [`data/README.md`](data/README.md).

## Level 1. Basics

### 1. November, counted in Dubai time

"How many purchase requests did we receive in November, how many did we approve, and what is the approval rate? November means Dubai time."

**Hint.** Purchases are rows with `mti = '0100'` and `processing_code = '00'`; reversals and refunds are not purchases. Filter on Dubai time, not on `ts_utc`.

**Expected.** 1 row: `requests`, `approved`, `approval_rate_pct`. Check: first row, `approved` = **24786**.

[Solution](solutions/01-november-counted-in-dubai-time.sql)

### 2. Approval rate by network

"Is any network approving noticeably less than the others?"

**Hint.** Same filter as task 1, grouped by `network`. Keep the counts next to the rate: a rate without its base hides small samples.

**Expected.** 3 rows: `network`, `requests`, `approved`, `approval_rate_pct`, highest rate first. Check: first row, `network` = **Jaywan**.

[Solution](solutions/02-approval-rate-by-network.sql)

### 3. How customers pay

"How much of our approved purchase value comes by chip, by tap, online and by magnetic stripe?"

**Hint.** Use `amount_aed`, not `amount`: a DCC sale carries the cardholder's currency in `amount`. The share needs the total of all approved purchases as its denominator.

**Expected.** 4 rows: `entry_mode`, `approved`, `amount_aed`, `share_pct`, by value. Check: first row, `entry_mode` = **chip**.

[Solution](solutions/03-how-customers-pay.sql)

### 4. Why purchases are declined

"Give me the five most common decline reasons and their share of all declines."

**Hint.** Declines are purchase requests with a response code other than `00`. A window function, `SUM(COUNT(*)) OVER ()`, gives the total next to each group.

**Expected.** 5 rows: `response_code`, `declines`, `share_of_declines_pct`. Check: first row, `declines` = **634**.

[Solution](solutions/04-why-purchases-are-declined.sql)

### 5. Peak hours

"At which three hours of the day, Dubai time, do we approve the most purchases?"

**Hint.** `strftime('%H', ts_utc, '+4 hours')` returns the Dubai hour as text, `'00'` to `'23'`.

**Expected.** 3 rows: `dubai_hour`, `approved`. Check: first row, `dubai_hour` = **19**.

[Solution](solutions/05-peak-hours.sql)

## Level 2. Joins and gaps

### 6. Turnover by emirate

"For each emirate: how many merchants and active terminals do we have, and what did they approve?"

**Hint.** The emirate is on `merchants`, the transaction on `authorisations`; `terminals` joins them. After the join there is one row per transaction, so count merchants and terminals with `COUNT(DISTINCT ...)`.

**Expected.** 7 rows: `emirate`, `merchants`, `active_terminals`, `approved`, `amount_aed`, by value. Check: first row, `merchants` = **32**.

[Solution](solutions/06-turnover-by-emirate.sql)

### 7. Merchants who did not trade

"Which merchants had no card activity at all in the period?"

**Hint.** Start from `merchants` and `LEFT JOIN` terminals and authorisations. Count a column of the right-hand table, not `*`: `COUNT(a.auth_id)` is 0 for a merchant without transactions, while `COUNT(*)` counts the row the left join keeps.

**Expected.** 3 rows: `merchant_id`, `name`, `onboarded_on`, `terminals`. Check: first row, `merchant_id` = **M056**.

[Solution](solutions/07-merchants-who-did-not-trade.sql)

### 8. Approved but never cleared

"Find approved purchases that were never presented to the network, are not reversed, and are at least three days old on 7 December."

**Hint.** Two anti-joins: no row in `presentments` with this `auth_id`, and no 0400 row pointing to it through `original_auth_id`. Test the right-hand key for NULL after the `LEFT JOIN`.

**Expected.** 23 rows: `auth_id`, `terminal_id`, `dubai_time`, `network`, `amount_aed`, `approval_code`. Check: first row, `auth_id` = **1657**.

[Solution](solutions/08-approved-but-never-cleared.sql)

### 9. Cleared without an authorisation

"Which purchases did we present to the networks without any authorisation behind them?"

**Hint.** The reverse of task 8: start from `presentments`. Try matching on `rrn` and `approval_code` as well, in case only the link is missing.

**Expected.** 9 rows: `clearing_id`, `merchant_id`, `terminal_id`, `network`, `clearing_date`, `amount_aed`, `rrn`, `approval_code`. Check: first row, `clearing_id` = **501653**.

[Solution](solutions/09-cleared-without-an-authorisation.sql)

### 10. A model that started failing

"Did the approval rate of any terminal model and entry mode drop after 18 November?"

**Hint.** Compare two periods in one pass with conditional aggregation: `AVG(CASE WHEN <period> THEN response_code = '00' END)`. The `CASE` returns NULL outside the period, and `AVG` skips NULLs. Leave out groups with fewer than 500 requests, where a few declines move the rate.

**Expected.** 7 rows: `model`, `entry_mode`, `rate_before`, `rate_after`, `change_pp`, largest drop first. Check: first row, `change_pp` = **-12.4**.

[Solution](solutions/10-a-model-that-started-failing.sql)

## Level 3. Reconciliation

### 11. Duplicate presentments

"Did we present any authorisation more than once? How much did we overcharge?"

**Hint.** Group `presentments` by `auth_id` and keep the groups with more than one row. Exclude NULL `auth_id`, or the records of task 9 form a group of their own.

**Expected.** 12 rows: `auth_id`, `copies`, `first_clearing_id`, `second_clearing_id`, `overcharged_aed`. Check: first row, `auth_id` = **1793**.

[Solution](solutions/11-duplicate-presentments.sql)

### 12. Reversed, then cleared anyway

"Which approvals were reversed, yet still presented?"

**Hint.** Join an approved 0100 to its successful 0400 through `original_auth_id`, then to `presentments` through `auth_id`.

**Expected.** 7 rows: `auth_id`, `reversal_auth_id`, `clearing_id`, `clearing_date`, `amount_aed`. Check: first row, `auth_id` = **1898**.

[Solution](solutions/12-reversed-then-cleared-anyway.sql)

### 13. Refunds without a purchase on the same network

"Which refunds have no earlier purchase by the same card, at the same merchant, on the same network?"

**Hint.** `NOT EXISTS` with three conditions: `pan_token`, `merchant_id` and `network`. A second subquery that lists the networks of the card's purchases at that merchant explains each row.

**Expected.** 6 rows: `clearing_id`, `merchant_id`, `pan_token`, `network`, `clearing_date`, `refund_aed`, `purchase_networks`. Check: first row, `clearing_id` = **502796**.

[Solution](solutions/13-refunds-without-a-purchase-on-the-same-network.sql)

### 14. Interchange at the wrong rate

"Recompute interchange under the CBUAE notice for UAE debit and prepaid purchases. Where does what we paid differ?"

**Hint.** Join each presentment to its merchant (for the MCC) and its card range (for the product). Look up the section A rule by MCC with one `LEFT JOIN` and the section B rule by product and channel with another; `COALESCE` takes section A when it exists. The fee is the rate in whole fils, rounded half up, `(amount * rate_bp + 5000) / 10000`, capped at `cap_fils`, or `fixed_fils` when there is one.

**Expected.** 8 rows: `clearing_id`, `merchant_id`, `mcc`, `product`, `entry_mode`, `amount_aed`, `charged_fils`, `expected_fils`. Check: first row, `clearing_id` = **500455**.

[Solution](solutions/14-interchange-at-the-wrong-rate.sql)

### 15. The payout that does not match the scheme

"Finance says merchant payouts and scheme settlement do not agree on two days. Which days, and by how much?"

**Hint.** Both tables have a `settlement_date` and a `gross` in fils. Stack them with `UNION ALL`, one column each, then group by date: that keeps dates that exist on one side only, which a plain join would drop.

**Expected.** 2 rows: `settlement_date`, `scheme_gross_aed`, `payout_gross_aed`, `difference_aed`. Check: first row, `difference_aed` = **1089.34**.

[Solution](solutions/15-the-payout-that-does-not-match-the-scheme.sql)

## Level 4. Monitoring and disputes

### 16. Jaywan cards on the wrong network

"Domestic Jaywan cards should go to Jaywan. How many went elsewhere, and from which terminals?"

**Hint.** Jaywan ranges have `card_ranges.is_jaywan = 1`. Group by terminal model and entry mode, and count both routes.

**Expected.** 10 rows: `model`, `entry_mode`, `jaywan_range_requests`, `routed_to_jaywan`, `routed_elsewhere`. Check: first row, `routed_elsewhere` = **31**.

[Solution](solutions/16-jaywan-cards-on-the-wrong-network.sql)

### 17. Currency conversion on UAE cards

"Did any till offer dynamic currency conversion to a UAE-issued card?"

**Hint.** A currency other than 784 means the sale was converted at the till. A UAE card is billed in dirhams.

**Expected.** 5 rows: `auth_id`, `merchant`, `dubai_time`, `masked_pan`, `network`, `currency`, `cardholder_amount`, `merchant_amount_aed`. Check: first row, `auth_id` = **759**.

[Solution](solutions/17-currency-conversion-on-uae-cards.sql)

### 18. Card testing on a donation page

"Flag any merchant and hour, Dubai time, with 20 or more declined online attempts."

**Hint.** Group by merchant and by `strftime('%Y-%m-%d %H:00', ts_utc, '+4 hours')`. Show the number of distinct cards and the average amount next to the count.

**Expected.** 1 row: `merchant_id`, `name`, `dubai_hour`, `attempts`, `declines`, `cards`, `avg_amount_aed`. Check: first row, `declines` = **74**.

[Solution](solutions/18-card-testing-on-a-donation-page.sql)

### 19. Disputes due this week

"Which open disputes must we answer by 14 December, and which have no deadline in our system?"

**Hint.** Keep `outcome = 'open'`. `due_by` is NULL for Jaywan: a filter `due_by <= '2026-12-14'` silently drops those rows, because a comparison with NULL is never true. Add them back with `OR due_by IS NULL`.

**Expected.** 9 rows: `dispute_id`, `network`, `reason_code`, `stage`, `stage_date`, `due_by`, `amount_aed`, `status`. Check: first row, `dispute_id` = **D0003**.

[Solution](solutions/19-disputes-due-this-week.sql)

### 20. Dispute rate by merchant

"Which five merchants have the highest share of purchases disputed?"

**Hint.** Count purchases and disputes in two separate subqueries, then join them. Joining `presentments` to `disputes` and then counting both in one query multiplies the rows.

**Expected.** 5 rows: `merchant_id`, `name`, `purchases`, `disputes`, `dispute_rate_pct`, `disputed_aed`. Check: first row, `merchant_id` = **M021**.

[Solution](solutions/20-dispute-rate-by-merchant.sql)
