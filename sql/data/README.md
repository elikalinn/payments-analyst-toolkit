# Data dictionary

Nine CSV files, UTF-8, one per table. An empty field means NULL. Everything is invented.

## Conventions

- Amounts are integers in minor units: 12550 = AED 125.50. Divide by 100.0 for dirhams.
- Timestamps ending in _utc are UTC. Dubai is UTC+4 all year. Dates (clearing_date, settlement_date, payout_date, opened_on) are Dubai business dates.
- Business days are Monday to Friday; 2 and 3 December 2026 are UAE public holidays.
- Terminals close their batch at 22:00 Dubai; the batch makes the 23:00 clearing cycle; the network settles on the next business day.
- Refunds are processing code 20 in authorisations and presentments, with positive amounts.
- SQLite dialect. Open with DB Browser for SQLite, DBeaver or the sqlite3 command line.

## merchants

| Column | Type | Meaning |
|---|---|---|
| `merchant_id` | TEXT PK | Merchant number, M001 to M060 |
| `name` | TEXT | Trading name (fictional) |
| `mcc` | TEXT | Merchant category code, 4 digits, as text |
| `city` | TEXT | City of the outlet or company |
| `emirate` | TEXT | One of the seven emirates |
| `channel` | TEXT | pos, ecom or pos+ecom |
| `pricing_model` | TEXT | blended (one rate for every card) or ic++ (interchange + scheme fee + markup) |
| `msc_rate_bp` | INTEGER | Blended merchant service charge in basis points (150 = 1.50%); for ic++ merchants, the fallback rate on cards without notice interchange |
| `markup_bp` | INTEGER | ic++ only: Tidewell markup in basis points; NULL for blended |
| `settlement_cycle` | TEXT | S+0: paid on the scheme settlement day; S+1: the next business day |
| `onboarded_on` | TEXT | Date the merchant agreement started (YYYY-MM-DD) |

## terminals

| Column | Type | Meaning |
|---|---|---|
| `terminal_id` | TEXT PK | Terminal ID as sent in DE 41, 8 characters |
| `merchant_id` | TEXT | Owner merchant -> merchants |
| `model` | TEXT | P1 Android, P2 countertop (chip only), P3 portable, S1 SoftPOS (tap only), ECOM payment page (virtual) |
| `kernel_list` | TEXT | Contact and contactless kernels loaded: C-2 Mastercard, C-3 Visa, Jaywan; NULL for ECOM |
| `installed_on` | TEXT | Installation date |
| `software_updated_on` | TEXT | Date of the last terminal software or SDK update |

## card_ranges

| Column | Type | Meaning |
|---|---|---|
| `bin6` | TEXT PK | First six digits of the card number |
| `brand` | TEXT | Visa, Mastercard or Jaywan |
| `is_jaywan` | INTEGER | 1 for Jaywan ranges (placeholders), else 0 |
| `cobadge_partner` | TEXT | For co-badged Jaywan cards: Visa or Mastercard; else NULL |
| `issuer_country` | TEXT | ISO 3166 alpha-3: ARE, GBR, USA, SAU, IND |
| `card_type` | TEXT | debit, credit or prepaid |
| `product` | TEXT | standard debit, premium debit, prepaid or credit: the product names used by interchange_rules |
| `note` | TEXT | Where the range comes from |

## interchange_rules

| Column | Type | Meaning |
|---|---|---|
| `rule_id` | INTEGER PK | Row number |
| `section` | TEXT | A: special segments by MCC; B: every other MCC, by product and channel |
| `segment` | TEXT | Segment name in the notice; General for section B |
| `mcc` | TEXT | Section A only |
| `product` | TEXT | Section B only: standard debit, premium debit, prepaid |
| `channel` | TEXT | Section B only: pos or ecom |
| `rate_bp` | INTEGER | Rate in basis points (75 = 0.75%); NULL for a fixed fee |
| `cap_fils` | INTEGER | Maximum per transaction in fils (3750 = AED 37.50) |
| `fixed_fils` | INTEGER | Fixed fee in fils (exchange houses: 200 = AED 2.00) |

## authorisations

| Column | Type | Meaning |
|---|---|---|
| `auth_id` | INTEGER PK | One row per request with its response |
| `mti` | TEXT | Request MTI: 0100 authorisation request, 0400 reversal; the response (0110, 0410) is folded into the same row |
| `processing_code` | TEXT | First two digits of DE 3: 00 purchase, 20 refund |
| `original_auth_id` | INTEGER | 0400 only: the 0100 it reverses |
| `terminal_id` | TEXT | -> terminals |
| `ts_utc` | TEXT | Time the host received the request, UTC, 'YYYY-MM-DD HH:MM:SS'. Dubai = UTC + 4 hours |
| `pan_token` | TEXT | Surrogate for the card number: the same card always has the same token |
| `masked_pan` | TEXT | First six and last four digits |
| `bin6` | TEXT | -> card_ranges |
| `network` | TEXT | Network the request was routed to: Visa, Mastercard or Jaywan |
| `card_type` | TEXT | debit, credit or prepaid (from the range table at the time) |
| `issuer_country` | TEXT | ISO 3166 alpha-3 |
| `entry_mode` | TEXT | chip, contactless, magstripe or ecom |
| `amount` | INTEGER | Transaction amount in minor units of currency (fils for AED, cents for USD, halalas for SAR) |
| `currency` | TEXT | ISO 4217 numeric: 784 AED, 840 USD, 682 SAR. Not 784 means dynamic currency conversion (DCC) |
| `amount_aed` | INTEGER | Merchant amount in fils; equals amount when currency = 784 |
| `response_code` | TEXT | DE 39 of the response, two characters |
| `approval_code` | TEXT | DE 38, six characters; only on approved 0100 |
| `stan` | TEXT | DE 11, restarts every UTC day |
| `rrn` | TEXT | DE 37: year digit, day of year, UTC hour, STAN. A reversal repeats the original RRN |

## presentments

| Column | Type | Meaning |
|---|---|---|
| `clearing_id` | INTEGER PK | One clearing record sent to the network |
| `auth_id` | INTEGER | -> authorisations; NULL when the host found no authorisation |
| `terminal_id` | TEXT | -> terminals |
| `merchant_id` | TEXT | -> merchants |
| `network` | TEXT | Visa, Mastercard or Jaywan |
| `pan_token` | TEXT | As in authorisations |
| `masked_pan` | TEXT | As in authorisations |
| `bin6` | TEXT | -> card_ranges |
| `entry_mode` | TEXT | As in authorisations |
| `processing_code` | TEXT | 00 purchase, 20 refund. Amounts are positive in both: sign refunds yourself |
| `amount` | INTEGER | Fils, AED. For a DCC sale, the merchant amount in dirhams |
| `currency` | TEXT | Always 784 here |
| `interchange` | INTEGER | Fils the acquirer pays the issuer, per CBUAE Notice 1998/2024; NULL for credit cards, foreign cards and refunds |
| `scheme_fee` | INTEGER | Fils; illustrative 0.10% on purchases, 0 on refunds. Not any network's tariff |
| `approval_code` | TEXT | Copied from the authorisation |
| `rrn` | TEXT | Copied from the authorisation |
| `cleared_at_utc` | TEXT | When the clearing file left Tidewell, UTC |
| `clearing_date` | TEXT | Dubai date of the clearing cycle |
| `settlement_date` | TEXT | Business day the network settled the record with Tidewell |

## scheme_settlement

| Column | Type | Meaning |
|---|---|---|
| `network` | TEXT | Visa, Mastercard or Jaywan |
| `settlement_date` | TEXT | Business day |
| `presentment_count` | INTEGER | Clearing records settled |
| `gross` | INTEGER | Fils: purchases minus refunds |
| `interchange` | INTEGER | Fils: sum of presentments.interchange (NULL counted as 0) |
| `scheme_fees` | INTEGER | Fils: sum of presentments.scheme_fee |
| `net` | INTEGER | Fils: gross - interchange - scheme_fees, received by Tidewell |

## merchant_payouts

| Column | Type | Meaning |
|---|---|---|
| `payout_id` | TEXT PK | Payout number |
| `merchant_id` | TEXT | -> merchants |
| `settlement_date` | TEXT | Scheme settlement date the payout engine expected for the sales it pays |
| `payout_date` | TEXT | Date the money reaches the merchant (S+0 or S+1) |
| `gross` | INTEGER | Fils: purchases minus refunds |
| `msc` | INTEGER | Fils: merchant service charge |
| `chargebacks` | INTEGER | Fils: disputes debited to the merchant |
| `net` | INTEGER | Fils: gross - msc - chargebacks |

## disputes

| Column | Type | Meaning |
|---|---|---|
| `dispute_id` | TEXT PK | Dispute case number |
| `clearing_id` | INTEGER | -> presentments |
| `network` | TEXT | Visa, Mastercard or Jaywan |
| `reason_code` | TEXT | Visa condition (10.4) or Mastercard code (4837); NULL for Jaywan, whose dispute rules are not public |
| `stage` | TEXT | chargeback or pre-arbitration |
| `opened_on` | TEXT | Date the first chargeback arrived |
| `stage_date` | TEXT | Date the current stage started |
| `due_by` | TEXT | Tidewell's deadline for the current stage: Visa 30 days, Mastercard 45 days for a chargeback and 30 for pre-arbitration; NULL for Jaywan |
| `amount` | INTEGER | Fils disputed |
| `outcome` | TEXT | open, accepted (merchant accepted liability) or represented (Tidewell answered) |
