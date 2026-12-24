# Solutions, and what they tell the business

The result of a query is half of the work. Under each file name stands the sentence an analyst would add to it.

## Level 1. Basics

### 1. November, counted in Dubai time

[`01-november-counted-in-dubai-time.sql`](01-november-counted-in-dubai-time.sql)

The same month counted by the server's UTC clock gives 26,812 requests instead of 26,828: 37 requests made just after midnight on 1 November have a UTC date of 31 October, and 21 made after midnight on 1 December still have a UTC date of 30 November. Agree the clock before comparing two reports; see [approval rate: one number, many causes](https://elikalinn.com/explainers/approval-rate-one-number-many-causes/).

### 2. Approval rate by network

[`02-approval-rate-by-network.sql`](02-approval-rate-by-network.sql)

The three rates are within about a percentage point of each other, so no network stands out for the month as a whole. A monthly average can still hide a fault on one terminal model or one day: task 10 finds one. Who sets each decline is in [the authorisation route](https://elikalinn.com/guides/authorisation-route/).

### 3. How customers pay

[`03-how-customers-pay.sql`](03-how-customers-pay.sql)

Taps lead by count and chip leads by value, because large tickets, such as school fees and jewellery, are inserted. Magnetic stripe is a fallback and carries the fraud liability questions of [card-present disputes](https://elikalinn.com/guides/disputes-chargebacks-uae/); a rising stripe share points to faulty chip readers.

### 4. Why purchases are declined

[`04-why-purchases-are-declined.sql`](04-why-purchases-are-declined.sql)

Codes 51 (not sufficient funds) and 05 (do not honour) are issuer decisions the acquirer cannot fix. Code 30, a format error, is different: whoever parsed the message rejected it, so it points at the acquirer's or the terminal's side. Meanings and owners are in [card response codes](https://elikalinn.com/resources/card-response-codes/).

### 5. Peak hours

[`05-peak-hours.sql`](05-peak-hours.sql)

Peak hours set the capacity the host and the network links must carry, and the quiet hours when changes can be deployed. Grouping by the UTC hour would show the peak at 15:00 and move the maintenance window into the evening rush. The legs a request crosses are in [the authorisation route](https://elikalinn.com/guides/authorisation-route/).

## Level 2. Joins and gaps

### 6. Turnover by emirate

[`06-turnover-by-emirate.sql`](06-turnover-by-emirate.sql)

With `COUNT(*)` instead of `COUNT(DISTINCT m.merchant_id)`, Dubai would report 15,203 merchants: one per transaction. Merchants without transactions are missing from this result altogether, because the inner join drops them; task 7 finds them.

### 7. Merchants who did not trade

[`07-merchants-who-did-not-trade.sql`](07-merchants-who-did-not-trade.sql)

One merchant joined on 26 November and has not started; two have been silent all month with a terminal in place. Silent terminals still cost rent, keys and software updates, and a merchant who stopped trading may have moved to another acquirer: a call for the sales team.

### 8. Approved but never cleared

[`08-approved-but-never-cleared.sql`](08-approved-but-never-cleared.sql)

Each row is a sale the merchant made and Tidewell will not be paid for: the issuer releases the cardholder's hold, and a late presentment can be disputed under Visa 11.3 or Mastercard 4808. Find out why the records missed the file before the timeframe runs out; see [clearing after approval](https://elikalinn.com/guides/clearing-after-approval/).

### 9. Cleared without an authorisation

[`09-cleared-without-an-authorisation.sql`](09-cleared-without-an-authorisation.sql)

No authorisation, by `auth_id` or by RRN, so these records are open to a "no authorisation" dispute: Visa 11.3 or Mastercard 4808, which [dispute reason codes](https://elikalinn.com/resources/dispute-reason-codes/) list. All nine come from P2 countertop terminals, which points to manually forced sales on one model. Three of them are already disputed.

### 10. A model that started failing

[`10-a-model-that-started-failing.sql`](10-a-model-that-started-failing.sql)

S1 SoftPOS taps fell by about twelve points, and the extra declines are code 30, format error. `terminals.software_updated_on` shows every S1 updated on 18 November: the new SDK version sends a message the host rejects. Roll it back, or fix the field mapping; [POS terminal parameters and keys](https://elikalinn.com/guides/pos-terminal-parameters-keys/) explains what a terminal update can change. The smaller drop online is task 18.

## Level 3. Reconciliation

### 11. Duplicate presentments

[`11-duplicate-presentments.sql`](11-duplicate-presentments.sql)

Each duplicate charged a cardholder twice and will come back as a Visa 12.6 or Mastercard 4834 dispute if it is not reversed first; some already have. The acquirer reverses the duplicate as soon as it finds it, as [clearing after approval](https://elikalinn.com/guides/clearing-after-approval/) describes.

### 12. Reversed, then cleared anyway

[`12-reversed-then-cleared-anyway.sql`](12-reversed-then-cleared-anyway.sql)

The terminal or the merchant cancelled these sales, the issuer released the hold, and the clearing file charged the cardholder anyway. Clearing must check reversals before it builds the file; [reversals, voids and refunds](https://elikalinn.com/guides/reversals-voids-refunds/) shows where the check sits.

### 13. Refunds without a purchase on the same network

[`13-refunds-without-a-purchase-on-the-same-network.sql`](13-refunds-without-a-purchase-on-the-same-network.sql)

Three refunds went to Jaywan for purchases that went through Visa or Mastercard: co-badged cards, refunded on a different network from the one that took the money. A refund should follow the original network, as [co-badged cards and routing](https://elikalinn.com/guides/co-badged-cards-routing/) explains. The other three cards never bought anything at that merchant: a pattern fraud teams look for, because a refund pays money out to a card.

### 14. Interchange at the wrong rate

[`14-interchange-at-the-wrong-rate.sql`](14-interchange-at-the-wrong-rate.sql)

All eight are school fees under MCC 8211 charged at the general rate: 0.75% or 1.00%, capped at AED 37.50 or 50.00, instead of education's 0.65%, capped at AED 32.50. The segment table missed the MCC for part of the month. The [interchange calculator](https://elikalinn.com/resources/interchange-calculator/) shows each rule; [the interchange cap in one table](https://elikalinn.com/explainers/the-interchange-cap-in-one-table/) the whole notice.

### 15. The payout that does not match the scheme

[`15-the-payout-that-does-not-match-the-scheme.sql`](15-the-payout-that-does-not-match-the-scheme.sql)

On Friday 20 November Tidewell paid merchants AED 1,089.34 that the networks settled only on Monday 23 November. To find the cause, look for presentments whose `clearing_date` is later than their batch date: eleven sales of one terminal from Thursday 19 November left in Friday's 23:00 file, missed Friday's settlement and waited for the weekend. The payout engine assumed the file was on time, so Tidewell funded the gap from its own money for a weekend. See [settlement: from cleared transactions to one net amount](https://elikalinn.com/guides/settlement-net-positions/) and [card accounting and reconciliation](https://elikalinn.com/guides/card-accounting-reconciliation/).

## Level 4. Monitoring and disputes

### 16. Jaywan cards on the wrong network

[`16-jaywan-cards-on-the-wrong-network.sql`](16-jaywan-cards-on-the-wrong-network.sql)

Every Jaywan card that went elsewhere was a co-badged card tapped on a P3. `terminals.kernel_list` shows why: P3 has no Jaywan contactless kernel, so the terminal used the card's Visa or Mastercard application. Measuring the routing share by terminal model is goal BG-01 of the [case study](https://elikalinn.com/resources/case-jaywan-acceptance-acquirer/); the mechanics are in [accepting Jaywan](https://elikalinn.com/guides/accepting-jaywan/) and [one co-badged card, two routes](https://elikalinn.com/explainers/one-cobadged-card-two-routes/).

### 17. Currency conversion on UAE cards

[`17-currency-conversion-on-uae-cards.sql`](17-currency-conversion-on-uae-cards.sql)

All five are UAE cards converted into US dollars at one jeweller: the cardholder pays a margin and a second conversion back into dirhams at the bank. Such sales are disputed under Visa 12.3 or Mastercard 4834, and two already are. The DCC provider needs the issuer country of each range, as [accepting Jaywan](https://elikalinn.com/guides/accepting-jaywan/) warns for co-badged cards; the cardholder's side is in [pay in AED or in your currency](https://elikalinn.com/explainers/pay-in-aed-or-in-your-currency/).

### 18. Card testing on a donation page

[`18-card-testing-on-a-donation-page.sql`](18-card-testing-on-a-donation-page.sql)

Eighty attempts of AED 1.00, each with a different card, at two in the morning, mostly declined as 14 (invalid card number), 54 (expired card), N7 (security code) and 05: someone is testing stolen card numbers on a donation page. The six approvals are working cards, and three are already disputed as fraud. Rate limits, a minimum amount and 3-D Secure close the door; see [e-commerce acquiring and 3-D Secure](https://elikalinn.com/guides/ecommerce-acquiring-3d-secure/) and [five ways cards are attacked](https://elikalinn.com/explainers/five-ways-cards-are-attacked/).

### 19. Disputes due this week

[`19-disputes-due-this-week.sql`](19-disputes-due-this-week.sql)

Five Visa cases fall due this week, and four Jaywan cases have no deadline because Jaywan's dispute rules are not public: someone must get the time limits from the participant documents, not guess them. The Visa and Mastercard windows behind `due_by` are in [dispute reason codes](https://elikalinn.com/resources/dispute-reason-codes/) and [disputes and chargebacks in the UAE](https://elikalinn.com/guides/disputes-chargebacks-uae/).

### 20. Dispute rate by merchant

[`20-dispute-rate-by-merchant.sql`](20-dispute-rate-by-merchant.sql)

The donation page of task 18 leads with only three disputes, because its sales are few; a rate needs its base beside it, and a single dispute at a small merchant moves the ranking. Schemes run monitoring programmes on disputes and fraud with their own definitions and thresholds; use theirs, not this ratio, before you warn a merchant. Dispute stages are in [two clocks of one dispute](https://elikalinn.com/explainers/two-clocks-of-one-dispute/).
