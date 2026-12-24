# Why did the approval rate drop from 92% to 78%?

An approval rate is one fraction, and three different things can move it: repeated attempts, a shift between channels, and payments that really fail more often. Only the last is a fault. This lab gives you a fall that contains all three. Allow 60 to 90 minutes with a spreadsheet, SQL or Python.

## The situation

Dunebrook Markets, a fictional UAE grocery chain, sells in stores, on its website, in its app and through a weekly box charged every Monday. On 21 December 2026 its head of payments forwards a chart: the approval rate was 92.4% in the four weeks to 22 November and 78.5% in the four weeks after. The note says: "The banks have become stricter. Which one do we call?"

The number is right. The explanation is not.

## The file

[Transactions (CSV)](transactions.csv) · [workbook with a blank decomposition table (.xlsx)](workbook.xlsx)

The file has 8,644 rows, one for each purchase request on Visa or Mastercard from Monday 26 October to Sunday 20 December 2026, Dubai time. Everything is invented; no card numbers are included. In Excel, use the workbook: opened directly, the CSV loses the leading zeros of `eci` and `response_code`.

| Column | Meaning |
|---|---|
| `order_id`, `attempt_no` | An order can have several requests: attempt 1 is the first, 2 and higher are repeats |
| `channel` | `store`, `web`, `app`, `recurring` (the weekly box, charged by the merchant) |
| `issuer_group` | The bank that issued the card, A to E |
| `app_version` | App payments only |
| `eci` | Electronic commerce indicator, web and app only. Visa: 05 authenticated with 3-D Secure, 06 attempted, 07 not authenticated. Mastercard: 02 and 01 |
| `amount_aed`, `response_code` | 00 is approved. Other codes are in the [reference table](https://elikalinn.com/resources/card-response-codes/) |

"Before" is weeks 1 to 4 (26 October to 22 November), "after" is weeks 5 to 8.

## Tasks

1. **Reproduce the chart.** Approved requests divided by all requests, before and after.
2. **Remove the repeats.** Recompute on first attempts only. How much of the fall disappears, and which channel produced it?
3. **Separate mix from rate.** On first attempts, how much of the fall comes from customers moving between channels, and how much from channels getting worse?
4. **Find the segment.** Cut the channel that fell by network and app version. Where is the approval rate lowest?
5. **Bank or merchant?** Which issuers send the new decline code? Show whether they became stricter.
6. **Count the money.** How many orders were lost to that code for good? What is the risk in the payments that were approved?
7. **Look at the repeats again.** Which weekly-box orders broke a scheme limit, and did the repeats pay off?

## Hints

- **Task 2.** `attempt_no` is enough; you do not need to join anything.
- **Task 3.** For each channel, mix effect = (share after − share before) × rate before; rate effect = share after × (rate after − rate before). Summed over channels, the two add up to the whole change.
- **Task 5.** Find a payment by the same bank's cards that lacks the suspected cause.
- **Task 6.** An order is lost if none of its attempts was approved.

## Check yourself

The [page of this lab](https://elikalinn.com/resources/lab-approval-rate-drop/) has a form that says which of your answers are wrong and gives a hint. The worked answers are in [`../solutions/approval-rate-drop.md`](../solutions/approval-rate-drop.md).
