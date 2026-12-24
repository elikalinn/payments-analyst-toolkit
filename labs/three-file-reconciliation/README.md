# Three-file reconciliation — terminals, clearing, bank

A shop is paid correctly only if three records agree: what its terminals took, what the acquirer cleared, and what the bank account received. Here are all three for one store and one week, with seven breaks planted in them. Find each one and explain the difference to the fils. Allow 60 to 90 minutes with a spreadsheet, SQL or Python.

## The situation

It is Tuesday 15 December 2026. You work in finance at **Dunebrook Markets**, a fictional grocery chain. Store 12 has four terminals, DBM12001 to DBM12004, and its acquirer is the fictional **Tidewell Payments**. The store manager says the card money "looks a bit low" for the week of Monday 7 to Sunday 13 December.

The store's agreement says (illustrative terms):

- A batch that reaches Tidewell by 23:00 clears the same day; a later one clears the next day. Clearing runs every day.
- A clearing date is paid on the next business day, Monday to Friday. Friday, Saturday and Sunday are paid together on Monday.
- Payout = sales − refunds − fee − VAT. The fee is 1.10% of the payout's sales, VAT is 5% of the fee, and each is rounded half up to the fils on the payout's total. A refund does not return the fee.

## The files

[Terminal batches (CSV, 1,016 rows)](terminal-batches.csv) · [Clearing report (CSV, 957 rows)](clearing.csv) · [Bank statement (CSV, 15 rows)](bank-statement.csv) · [All three in one workbook (.xlsx)](workbook.xlsx)

| File | Column | Meaning |
|---|---|---|
| Terminal batches | `business_date`, `terminal_id`, `batch_no`, `batch_closed_at` | The batch a transaction belongs to and when it was sent |
| | `type`, `status` | SALE or REFUND; a VOIDED sale was cancelled at the till and must not be cleared |
| | `amount_aed`, `approval_code`, `rrn` | Always positive; the issuer's code; the retrieval reference number |
| Clearing report | `clearing_date`, `payout_date`, `network` | When it cleared, when it is due to be paid, and on which network |
| | `arn` | Acquirer reference number, 23 digits, one per clearing record |
| | `terminal_id`, `batch_no`, `rrn`, `type`, `amount_aed` | As Tidewell cleared them |
| Bank statement | `booking_date`, `description`, `credit_aed` | Payouts are described as TIDEWELL PAYMENTS CARD PAYOUT |

Everything is invented and card numbers are masked. In Excel, import the CSV columns `rrn`, `approval_code` and `arn` as text, or use the workbook: opened directly, Excel drops leading zeros and rounds the ARN.

## Tasks

1. **Control totals.** Count and add up completed sales and refunds in the terminal file, and sales and refunds in the clearing report. What is the difference between the two net totals?
2. **Match.** Choose a key and match the two files. How many pairs, how many rows on one side only, and how many voided sales are correctly absent from clearing?
3. **One side only.** Explain every completed transaction that never cleared and every clearing record the terminals do not know.
4. **Matched, but different.** Three pairs carry the same key and different content. Find them.
5. **Timing.** One batch cleared on a different date from its business date. Is it a loss?
6. **The bank.** Rebuild each payout from the clearing report and compare it with the bank. Which payout is wrong, and by how much?
7. **The bridge.** Go from the terminals' net total to the money received, one line per cause, with nothing unexplained.
8. **Who acts.** Who owes whom, before fees? Which cardholders are out of pocket?

## Hints

- **Task 2.** `rrn` alone would work here, but add `terminal_id`: a reference number is only unique within the system that assigned it. In Excel, the key is `=B2&"|"&M2` in the terminal file and `=F2&"|"&H2` in the clearing report.
- **Task 4.** Compare `status`, `type` and `amount_aed` across each pair. A difference divisible by nine often means two digits changed places.
- **Task 6.** The first Tidewell credit on the statement pays for days before your files begin.
- **Not a break.** Two sales of AED 35.00 on one card, four minutes apart, have different RRNs and approval codes. They are two purchases.

## Check yourself

The [page of this lab](https://elikalinn.com/resources/lab-three-file-reconciliation/) has a form that says which of your answers are wrong and gives a hint. The worked answers are in [`../solutions/three-file-reconciliation.md`](../solutions/three-file-reconciliation.md).
