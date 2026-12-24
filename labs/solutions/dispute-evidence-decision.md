# Worked answers: dispute evidence — defend, accept or ask for more

Tasks and data: [`labs/dispute-evidence-decision`](../dispute-evidence-decision/)

## Task 1

| Case | Dispute date | Reply by | Days left | Form |
|---|---|---|---|---|
| **C5** Visa 12.6 | 24 Nov | **Thu 24 Dec 2026** | 3 | Dispute response |
| C1 Visa 10.4 | 2 Dec | Fri 1 Jan 2027 | 11 | Pre-arbitration |
| C4 Visa 10.4 | 4 Dec | Sun 3 Jan 2027 | 13 | Pre-arbitration |
| C2 Visa 13.1 | 7 Dec | Wed 6 Jan 2027 | 16 | Dispute response |
| C6 Mastercard 4853 | 9 Dec | Sat 23 Jan 2027 | 33 | Second presentment |
| C3 Mastercard 4853 | 11 Dec | Mon 25 Jan 2027 | 35 | Second presentment |

The smallest case is the most urgent. Weekends and holidays do not move a scheme deadline, so aim for Thursday 31 December in C1. The [deadline calculator](https://elikalinn.com/resources/chargeback-deadline-calculator/) gives the same dates.

## Task 2

**C1: yes.** The 3-D Secure record names RRN 629917568525, the disputed payment, and the log shows ECI 05 with an authentication value.

**C4: no.** The record names RRN 631316328184, the attempt at 20:14, which was declined with 51. The customer tried again at 20:19 and that attempt, RRN 631316745954, was approved with **ECI 07 and no authentication value**. It is the one that cleared. The merchant sent true evidence about the wrong transaction.

## Task 3

| Case | Decision | Reason |
|---|---|---|
| C1 | **Defend** | Authenticated: the dispute is invalid under 10.4 |
| C2 | **Ask for more** | Tracking says "Al Barsha, Dubai": a partial address |
| C3 | **Accept** | The merchant's own help desk log holds the cancellation of 2 November, as its terms allow; the charge is from 15 November |
| C4 | **Accept** | Not authenticated, delivered to the door with no name, no earlier orders. Visa also bars an invalid pre-arbitration |
| C5 | **Ask for more** | One receipt for two payments |
| C6 | **Defend in part** | AED 500.00 was due and AED 320.00 was refunded |

## Task 4

**C1, AED 1,180.00.** Send the authorisation record with ECI 05 and the authentication value, and the 3-D Secure record with the same RRN. The proof of delivery adds nothing the authentication has not settled.

**C6, AED 320.00.** Send a partial second presentment with the refund's date, amount and ARN 79991016329000000733373. It must go in now: Mastercard expects a refund made before the second presentment to be documented there, not later. Accept the other **AED 180.00**, which the merchant's own return note says is due, and tell the store not to refund it as well, or the cardholder is paid twice.

## Task 5

**C5, today, answer by Wednesday 23 December:** "Please send the itemised receipt or till journal for the second sale: store 12, 12 November, 18:09, RRN 631614756240, AED 64.50. We hold the receipt for 18:02 only. Visa needs proof that the two payments bought different goods." The counters 0147 and 0148 show that the card was tapped twice, but a cashier can take one basket twice. If nothing arrives, accept on 24 December.

**C2, answer by Wednesday 30 December:** "Please get the courier's proof of delivery for order 88120 showing the full address, Villa 14, Street 23, Al Barsha 2, with the recipient or a photograph. The tracking page shows only the area, which Visa does not accept."

## Task 6

|  | Cases | AED |
|---|---|---|
| Defended | C1 1,180.00 + C6 320.00 | **1,500.00** |
| Accepted | C3 89.00 + C4 640.00 + C6 180.00 | **909.00** |
| Waiting | C2 415.00 + C5 64.50 | **479.50** |
| Total |  | 2,888.50 |

## Task 7

- **C2.** The courier contract must require proof of delivery with the full address.
- **C3.** A cancellation in the help desk must stop the billing run, with a confirmation to the customer.
- **C4.** The web shop must not resend a declined order without authentication. Visa does not let a merchant change the ECI on a reattempt to get a different result ([response codes](https://elikalinn.com/resources/card-response-codes/)).
- **C5.** Tills must keep an itemised receipt per payment, findable by RRN.
- **C6.** The refund amount must come from the return note, not be typed at the terminal.

## What this looks like at work

The packs are messier, but the order of work is the same: deadline, record, rule, document, decision. Ask for a missing document once and precisely, accept lost cases quickly, and count the causes: a fixed process saves more than a won case. The full cycle is in the guide to [disputes and chargebacks in the UAE](https://elikalinn.com/guides/disputes-chargebacks-uae/).

## Sources

- Visa. [Visa Core Rules and Visa Product and Service Rules](https://usa.visa.com/content/dam/VCOM/download/about-visa/visa-rules-public.pdf), 24 October 2026: sections 11.3.2, 11.3.3 and 11.6.1; tables 11-29, 11-32, 11-83 and 11-95.
- Mastercard. [Chargeback Guide, Merchant Edition](https://www.mastercard.com/content/dam/public/mastercardcom/na/global-site/documents/chargeback-guide.pdf), 13 May 2025: Cardholder Dispute (4853), Refund Not Processed and Cardholder Dispute of a Recurring Transaction; Rights and Obligations.
