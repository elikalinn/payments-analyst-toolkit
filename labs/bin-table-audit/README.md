# Audit a card range (BIN) table with ten planted faults

A card range table tells an acquirer's host which network a card number belongs to, what kind of card it is and where it was issued. A wrong row can decline a good card, or approve it and get something else wrong. This lab gives you both kinds. Allow 60 to 90 minutes with a spreadsheet, SQL or Python.

## The situation

On Monday 14 December 2026 Tidewell Payments, a fictional UAE acquirer, loaded a new card range table into its authorisation host. On Tuesday support calls rose: "card not supported" at tills that had worked the day before. Operations wants the table fixed tonight; finance wants to know whether anything went wrong quietly.

You have the table, a clean file from the networks and Tuesday's transactions. Ten faults are planted.

## The files

[Host table](host-table.csv) · [network file](network-file.csv) · [transactions](transactions.csv) (CSV) · [all three with an answer sheet (.xlsx)](workbook.xlsx)

**All ranges are test data.** The first six digits come from public test card numbers; the issuer country and product attached to them are invented. Al Etihad Payments does not publish Jaywan's ranges, so 999901 to 999903 are placeholders: no real card starts with them. In Excel, use the workbook: opened directly, a CSV loses the leading zero of codes such as 05.

| File | Rows | Columns that need a word of explanation |
|---|---|---|
| `host-table` | 46 | `range_low`, `range_high`: first eight digits, inclusive. `pan_length`: digits the card number must have. `active_from`: the row is ignored before this date |
| `network-file` | 46 | The same fields, merged from the networks' own files. Treat it as correct |
| `transactions` | 1,400 | `card_prefix8`: first eight digits. `network_routed`: empty when the request never left the host. `dcc_offered`: the terminal offered to charge the card's home currency. `response_code`: the answer at the till |

How this host works (lab rules; [real hosts differ](https://elikalinn.com/resources/bin-range-checker/)):

- Among active rows that contain the first eight digits, the narrowest wins. If two are equally narrow, the lower one in the file wins.
- No row: declined with 15, no such issuer. Wrong card length: declined with 14.
- Dynamic currency conversion (DCC) is offered in stores on Visa and Mastercard cards whose country in the table is not ARE.

## Tasks

1. **Rows that are wrong on their own.** Without the network file, find four rows that cannot be right.
2. **Overlaps.** List every pair of rows that share numbers. Which pair is a real conflict?
3. **Missing ranges.** Which two network ranges were never loaded? What happens to a card in each?
4. **Wrong attributes.** Two more rows have the right bounds and the wrong product or country. Which?
5. **The visible damage.** How many of Tuesday's 15 declines did the table cause? Split them by fault.
6. **The silent damage.** How many UAE cardholders were offered DCC? By how much does the interchange that the table predicts differ from the right figure on the rows with a wrong product?
7. **Fix order.** Rank the faults and write the checks that would have stopped the load.

## Hints

- **Task 1.** Public first digits are in the [card number checker](https://elikalinn.com/resources/card-number-checker/), and American Express numbers have 15 digits.
- **Task 2.** Two ranges overlap when each starts before the other ends.
- **Task 3.** Look for the range first, then for the row that would catch it.
- **Task 6.** CBUAE Notice 1998/2024 sets 0.75% for standard debit in store and 1.00% online, and 1.00% for prepaid in both. Every shop in the file is in the notice's general segment. Round each approved payment to the fils ([calculator](https://elikalinn.com/resources/interchange-calculator/)).

## Check yourself

The [page of this lab](https://elikalinn.com/resources/lab-bin-table-audit/) has a form that says which of your answers are wrong and gives a hint. The worked answers are in [`../solutions/bin-table-audit.md`](../solutions/bin-table-audit.md).
