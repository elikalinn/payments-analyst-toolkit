# Worked answers: why did the approval rate drop from 92% to 78%?

Tasks and data: [`labs/approval-rate-drop`](../approval-rate-drop/)

## Task 1

Before: 3,492 of 3,779, **92.41%**. After: 3,818 of 4,865, **78.48%**. The fall is 13.9 points.

## Task 2

First attempts: 3,430 of 3,640, **94.23%**, then 3,678 of 4,240, **86.75%**. That is a fall of 7.5 points, so **6.4 of the 13.9 points are repeats**. Repeat requests grew from 139 to 625, and 423 of the 625 are weekly-box charges. A repeat of a declined charge is usually declined again, so every extra one lowers the raw rate without losing a new sale.

## Task 3

| Channel | Share before → after | Rate before → after | Mix, points | Rate, points |
|---|---|---|---|---|
| store | 68.1% → 42.9% | 97.06% → 96.92% | −24.47 | −0.06 |
| web | 14.3% → 16.5% | 88.08% → 87.86% | +1.96 | −0.04 |
| app | 11.5% → 34.9% | 90.00% → 74.05% | +21.03 | −5.57 |
| recurring | 6.0% → 5.7% | 85.00% → 84.58% | −0.33 | −0.02 |
| **Total** |  |  | **−1.80** | **−5.68** |

Rows are rounded separately. Read the mix column only as a total: customers moved from stores, which approve 97%, to the app, which approved 90% even before. That costs 1.8 points and nothing is broken. The other 5.7 points are real, and all but 0.1 of them sit in the app.

So 13.9 = 6.4 repeats + 1.8 mix + 5.7 real.

## Task 4

App, first attempts, after:

| Network | Version 5.1.4 | Version 5.2.0 |
|---|---|---|
| Visa | 242 of 268, 90.3% | **321 of 620, 51.8%** |
| Mastercard | 153 of 169, 90.5% | 380 of 423, 89.8% |

One cell out of four. Version 5.2.0 first appears on Wednesday 25 November.

## Task 5

The new code is **1A**, additional customer authentication required: 339 requests, all Visa, all from version 5.2.0, all with ECI 07, all from **issuers B and D**. Before the release every Visa app payment carried 05 or 06. Version 5.2.0 sends 07 on every one, so the 3-D Secure result no longer reaches the authorisation for Visa.

The banks did not change. On the web, where Visa payments still carry 05 or 06, B approved 87.5% before and 88.2% after, and D 87.5% and 88.9%. In the old app version both approved 90%. B and D refuse any unauthenticated Visa payment; A, C and E let it through. Issuer B's overall rate fell by 17 points, which is why a report by bank points at the wrong party.

The extract proves where the value is lost, not why. The release notes and one captured request from each version settle that.

## Task 6

263 orders met a 1A. In 67 the customer paid with another card; **196 orders, AED 32,220.50**, were never paid.

The quieter figure is larger: **321 payments, AED 55,207.50**, were approved with ECI 07. Under Visa's rules a card-absent fraud dispute (10.4) is available against them, so the merchant, through its acquirer, carries a loss that the issuer would normally bear after an authenticated payment ([decoder](https://elikalinn.com/resources/three-d-secure-result-decoder/)).

## Task 7

Until 6 December a declined box was retried once a day, up to three times. From Monday 7 December the job retries every three hours for three days. Fifteen orders reached 25 attempts. **Seven are Visa**, declined with 51, a category 2 code: Visa permits up to 20 attempts in 30 days.

It did not help. In weeks 5 and 6, 47 repeats recovered 12 of 20 declined boxes; in weeks 7 and 8, 376 repeats recovered 2 of 17. Two weeks are a small sample, but nothing here argues for the new schedule.

## What this looks like at work

The reply to the note is three sentences, each with an owner. The app team fixes the 3-D Secure values for Visa in version 5.2.0 and, until then, routes those payments through the old flow. The subscriptions team restores the daily retry. Reporting shows first attempts by channel next to the raw rate, so that a busy app or a retry job never again looks like a strict bank.

Keep the order: definition, repeats, mix, segment, cause. Starting from the bank with the worst rate would have led to issuer B, and to a phone call that fixes nothing.

## Sources

- Visa. [Visa Core Rules and Visa Product and Service Rules](https://usa.visa.com/content/dam/VCOM/download/about-visa/visa-rules-public.pdf), 24 October 2026: Table 7-2 (codes 1A and 51, attempts in 30 days) and the invalid-dispute conditions of 10.4.
