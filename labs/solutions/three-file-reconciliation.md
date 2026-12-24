# Worked answers: three-file reconciliation — terminals, clearing, bank

Tasks and data: [`labs/three-file-reconciliation`](../three-file-reconciliation/)

## Task 1

|  | Sales | AED | Refunds | AED | Net, AED |
|---|---|---|---|---|---|
| Terminals, completed | 985 | 102,832.05 | 14 | 1,531.75 | 101,300.30 |
| Clearing | 945 | 100,637.45 | 12 | 1,259.60 | 99,377.85 |

Clearing is **AED 1,922.45** lower. Errors in both directions are hiding inside that total. The 17 voided sales, AED 1,760.10, stay out of it.

## Task 2

The key is `terminal_id` plus `rrn`. There are **956 pairs**. **44** completed terminal rows have no clearing record, and **1** clearing record has no terminal row. Of the 17 voided sales, **16** are correctly absent; the seventeenth is one of the 956 pairs, which is already a finding. Both files check: 956 + 44 + 16 = 1,016, and 956 + 1 = 957.

## Task 3

**Break 1, a batch that never cleared.** All 44 rows are batch **217** of terminal DBM12004, closed on Saturday 12 December at 22:37. Sales are AED 3,941.00 and refunds AED 123.15, so AED 3,817.85 net is missing.

**Break 2, someone else's sale.** The clearing record for AED 1,349.00 on 13 December comes from terminal **TWP55107**, which is not in store 12. Another merchant's terminal is linked to Dunebrook's merchant number, and that merchant is short of the same amount.

## Task 4

| Break | RRN | Terminals say | Clearing says | Effect on the net, AED |
|---|---|---|---|---|
| 3. Void that did not arrive | 634109100555 | Sale of 212.40, voided | Sale of 212.40 | +212.40 |
| 4. Refund cleared as a sale | 634311100779 | Refund of 149.00 | Sale of 149.00 | +298.00 |
| 5. Wrong amount | 634508100411 | 326.50 | 362.50 | +36.00 |

The refund counts twice: the store should have paid 149.00 and received it instead. The wrong amount is a transposition: 36.00 is four times nine.

## Task 5

**Break 6.** Batch **293** of DBM12003 closed on Thursday 10 December at 23:48, after the 23:00 cut-off. Its 35 records, AED 3,378.65 net, cleared on Friday and were paid on Monday 14 December, not Friday 11. Nothing is lost: it is a timing break that closed itself. Still ask why, because the other 27 batches closed before 22:40.

## Task 6

| Paid | Sales | Refunds | Fee | VAT | Expected | Bank | Difference |
|---|---|---|---|---|---|---|---|
| Tue 8 Dec | 15,084.75 | 45.25 | 165.93 | 8.30 | 14,865.27 | 14,865.27 | 0.00 |
| Wed 9 Dec | 13,623.90 | 423.70 | 149.86 | 7.49 | 13,042.85 | 11,542.85 | **−1,500.00** |
| Thu 10 Dec | 14,250.75 | 51.95 | 156.76 | 7.84 | 14,034.20 | 14,034.20 | 0.00 |
| Fri 11 Dec | 9,689.10 | 0.00 | 106.58 | 5.33 | 9,577.19 | 9,577.19 | 0.00 |
| Mon 14 Dec | 47,988.95 | 738.70 | 527.88 | 26.39 | 46,695.98 | 46,695.98 | 0.00 |

**Break 7.** Wednesday's payout is AED 1,500.00 short and no clearing record explains it. A round amount suggests a deduction outside clearing, such as a reserve, a chargeback or a correction, but the files cannot say which. Ask Tidewell for the adjustment advice. The credit of AED 48,739.16 on 7 December pays for 4 to 6 December and stays out.

## Task 7

| Step | AED |
|---|---|
| **Terminals, net of refunds** | **101,300.30** |
| 1. Batch 217 never cleared | −3,817.85 |
| 2. Sale from another merchant's terminal | +1,349.00 |
| 3. Voided sale cleared | +212.40 |
| 4. Refund cleared as a sale | +298.00 |
| 5. Transposed amount | +36.00 |
| 6. Late batch, cleared and paid within the week | 0.00 |
| **Clearing report, net** | **99,377.85** |
| Fees, 1.10% of sales | −1,107.01 |
| VAT on fees | −55.35 |
| **Payouts expected** | **98,215.49** |
| 7. Unexplained deduction on 9 December | −1,500.00 |
| **Payouts received** | **96,715.49** |

## Task 8

Tidewell owes the store AED 3,817.85 for the batch and AED 1,500.00 for the deduction, unless it can justify it. The store holds AED 1,895.40 that is not its own (212.40 + 298.00 + 36.00 + 1,349.00). Net, **Tidewell owes AED 3,422.45** before fees.

Three cardholders are out of pocket by **AED 546.40**: a cancelled sale, a charge instead of a refund, and 36.00 too much. Correct those before they become disputes.

Batch 217 is urgent too. Visa expects a card-present sale to be presented within 5 calendar days of authorisation and Mastercard within 7 ([clearing guide](https://elikalinn.com/guides/clearing-after-approval/)), so its Visa sales should go out by Thursday 17 December. Jaywan's time limit is not public: ask Tidewell.

## What this looks like at work

Seven breaks in one week is unusual; each of them alone is not. The daily control is short: count and total per batch, then payout against clearing, and single transactions only where a total disagrees. Three requirements prevent most repeats: the acquirer confirms every batch by number, count and amount; a void is repeated until acknowledged; every deduction from a payout carries a reference. The acquirer's side of this work is in the [reconciliation case study](https://elikalinn.com/resources/case-reconciliation-gap-investigation/).
