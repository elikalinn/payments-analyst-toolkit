# Dispute evidence — defend, accept or ask for more

A merchant sends a file for every dispute, and every file comes with a letter saying the customer is wrong. The analyst's job is to read what the documents prove, about which transaction, under which rule. Six packs are on your desk: some are worth defending, some are lost, and some are not ready. Allow 45 to 60 minutes.

## The situation

It is Monday 21 December 2026. You handle disputes at **Tidewell Payments**, a fictional UAE acquirer. All six cases concern **Dunebrook Markets**, a fictional grocery chain with stores, a web shop and a monthly delivery pass. Jaywan's dispute rules are not public, so every case is on Visa or Mastercard.

### The rules you need

| Case type | A valid answer needs |
|---|---|
| Visa 10.4, card-absent fraud | ECI 05 and the authentication value in the authorisation request, after the issuer confirmed the cardholder by EMV 3-D Secure: the dispute is then invalid. Without that, compelling evidence linking the cardholder to the purchase |
| Visa 12.6, duplicate | Two separate receipts, or another record proving that the two payments bought separate goods |
| Visa 13.1, not received | Proof of delivery with the **full** delivery address. Tracking with a partial address is not accepted |
| Mastercard 4853, recurring | Documents showing that the cancellation terms were not met, the service was used after cancellation, or the subscription was properly disclosed. A statement that the cardholder never contacted the merchant is not valid |
| Mastercard 4853, refund not processed | Proof that the refund was made or was not due. A partial refund answers only for its own amount |

ECI is the electronic commerce indicator: 05 means authenticated, 07 not authenticated. **Reply times** in calendar days: Visa 30 from the dispute's processing date, as a pre-arbitration attempt for fraud (category 10) and as a dispute response for categories 12 and 13; Mastercard 45 from the chargeback's Central Site Business Date, as a second presentment.

## The files

[Cases (CSV, 6 rows)](cases.csv) · [Host log (CSV, 12 rows)](host-log.csv) · [Evidence (CSV, 18 rows)](evidence.csv) · [Workbook with an empty decision sheet (.xlsx)](workbook.xlsx)

| File | Column | Meaning |
|---|---|---|
| Cases | `arn` | Acquirer reference number of the disputed clearing record |
| | `dispute_date` | The date the reply time counts from |
| | `disputed_aed`, `issuer_message` | The amount and the claim |
| Host log | `time_dubai`, `response_code`, `rrn` | Every attempt on these cards; 00 is approved |
| | `eci`, `auth_value` | Visa online payments: the indicator, and whether an authentication value was sent |
| | `atc` | The chip's transaction counter, one higher for each use |
| | `arn`, `original_arn` | The clearing record; for a refund, also the purchase it refunds |
| Evidence | `supplied_by`, `document`, `content` | Who sent it, what it is, what it says |

Import `arn` and `rrn` as text, or use the workbook. People, addresses and amounts are invented.

## Tasks

1. **Deadlines.** Give the last day to reply and the form of the reply for each case. Which case is first?
2. **The record.** Find the disputed transaction in the host log. For the two fraud cases, does the 3-D Secure record belong to it?
3. **Decide.** Defend, defend in part, accept, or ask for more: six decisions, one sentence of reason each.
4. **The defence.** For the cases you defend, name the amount and the documents you send.
5. **The request.** For the cases you cannot decide, write to the merchant: which document, why, and by when.
6. **The money.** Add up what is defended, accepted and waiting.
7. **The causes.** Five of the six cases show a fault at Dunebrook. What should change?

## Hints

- **Task 2.** Match on `arn` first, then compare the RRN inside the evidence with the RRN in the log.
- **Task 3.** Ignore the letters. Ask of each document: does it prove the point the rule names, for this transaction?
- **C5.** Two approvals prove two payments. Do they prove two purchases?
- **C6.** Compare what was due with what was sent.

## Check yourself

The [page of this lab](https://elikalinn.com/resources/lab-dispute-evidence-decision/) has a form that says which of your answers are wrong and gives a hint. The worked answers are in [`../solutions/dispute-evidence-decision.md`](../solutions/dispute-evidence-decision.md).
