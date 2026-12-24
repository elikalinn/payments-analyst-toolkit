# Settlement net position — from gross sales to net cash

An acquirer never receives its merchants' sales. It receives one net amount per network, after refunds, chargebacks, interchange and fees, and pays its merchants a different net amount, after its own fee, VAT and reserves. This lab builds both sides for one day and explains the gap between them. Allow 60 to 90 minutes.

## The situation

You are the analyst at **Tidewell Payments**, a fictional UAE acquirer. It is Tuesday 15 December 2026, a settlement day. Finance has drafted the day's position with each network, and none of the three drafts agrees with the amount the network advised. By noon you need the right figures and the reason for each difference.

**Position with each network** = purchases − refunds − chargebacks + second presentments − interchange on purchases + interchange on refunds − scheme fee.

**Payout to each merchant** = purchases − refunds − chargebacks + second presentments − MDR − VAT, then the reserve.

The rules of this lab:

- **Interchange** is calculated per record, rounded half up to the fils, then capped. Debit and prepaid rates follow [CBUAE Notice 1998/2024](https://elikalinn.com/resources/interchange-calculator/). The 1.50% on credit cards is a lab assumption, as is applying the notice to Jaywan, which it does not name.
- **Refunds** return interchange at the same rate and cap. Chargebacks and second presentments move the transaction amount only. Both are lab assumptions; the schemes set the real rules.
- **Scheme fee**: 0.10% of purchases, rounded on each network's total. An assumption for all three networks; Jaywan's fees are not public.
- **MDR** (merchant discount rate) is charged on purchases and not returned on refunds. VAT is 5% of the MDR. Each is rounded on the merchant's total.
- **Rolling reserve**, travel agency only: 10% of the day's payout is held for 90 calendar days and released on the first business day on or after day 90.
- **Timing**: merchants are paid at 10:00, the networks settle at 15:00. A payout below zero is not collected; it is carried to the next day.

## The files

[Clearing records (CSV, 730 rows)](records.csv) · [Merchants](merchants.csv) · [Rates](rates.csv) · [Reserve ledger](reserve-ledger.csv) · [Finance's draft](position-draft.csv) · [All in one workbook (.xlsx)](workbook.xlsx)

| File | Column | Meaning |
|---|---|---|
| Records | `network`, `merchant_id` | Who carried the transaction and whose it is |
| | `record_type` | PURCHASE, REFUND, CHARGEBACK, SECOND_PRESENTMENT |
| | `product`, `channel` | STD_DEBIT, PREM_DEBIT, PREPAID or CREDIT; POS or ONLINE |
| | `amount_aed` | Always positive: the record type gives the sign |
| Merchants | `mcc`, `mdr_pct`, `reserve_pct` | Merchant category code, fee rate, reserve rate |
| Rates | `mcc`, `rate_pct`, `cap_aed` | "any other" means every MCC the table does not name; an empty cap means none |
| Reserve ledger | `hold_date`, `held_aed`, `released_on` | One row per day held; `released_on` is empty while the money is still held |
| Draft | `line`, `records`, `amount_aed` | Signed amounts, with the draft net and the network's advice per network |

All merchants, amounts and reserves are invented.

## Tasks

1. **Gross.** Add up purchases, refunds, chargebacks and second presentments per network.
2. **Interchange.** Calculate it for every purchase. How many purchases does the cap reduce, and what is the total?
3. **Net position.** Build the three positions and check them against the networks' advice.
4. **The draft.** Each network's draft has exactly one wrong line. Find it, and say what finance did.
5. **Payouts.** What do Dunebrook Markets and the travel agency receive? Which reserve amount is released today?
6. **The hotel.** Its refunds exceed its sales. What happens at 10:00, and who carries the money?
7. **The day in cash.** Compare total payouts with total receipts. How much of the difference is Tidewell's income?

## Hints

- **Task 2.** The petrol station has its own rate; every other debit or prepaid purchase uses "any other". Multiply, round, then compare with the cap.
- **Task 3.** If you are a few fils out, you rounded a total instead of each record.
- **Task 4.** Work out the size of each error first. An error of twice a line's value is usually a sign.
- **Task 5.** Count 90 days back from today, then look for that `hold_date`.
- **Task 7.** Four things separate receipts from payouts: Tidewell's margin, VAT, the reserve and the hotel.

## Check yourself

The [page of this lab](https://elikalinn.com/resources/lab-settlement-net-position/) has a form that says which of your answers are wrong and gives a hint. The worked answers are in [`../solutions/settlement-net-position.md`](../solutions/settlement-net-position.md).
