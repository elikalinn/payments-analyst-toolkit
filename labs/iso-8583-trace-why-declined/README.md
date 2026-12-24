# Read the ISO 8583 trace, find why it was declined

A response code says how a payment ended, not why. "Insufficient funds" can mean a poor customer or a wrong decimal point. In this lab you read eight traces, field by field, and separate what the issuer decided from what the acquirer caused. Allow 45 to 60 minutes; no knowledge of bitmaps is needed.

## The situation

It is the evening of Monday 14 December 2026. You are the analyst on duty at **Tidewell Payments**, a fictional UAE acquirer. **Dunebrook Markets**, a fictional grocery chain, has sent eight complaints from store 12 and its web shop. The first-line note on every ticket is the same: "declined by the bank". You have the messages between terminal and host, and between host and card network.

## The files

[Messages (CSV, 61 rows)](messages.csv) · [Complaints](traces.csv) · [Terminal set-up](terminals.csv) · [Card range table](ranges.csv) · [All in one workbook (.xlsx)](workbook.xlsx)

| Column in Messages | Meaning |
|---|---|
| `from_to`, `link` | Who sent the message to whom; the network line used, A or B |
| `mti` | 0100 request, 0110 response, 0400 reversal, 0410 reversal response |
| `de4_amount` | Amount in fils, 12 digits: 000000008500 is AED 85.00 |
| `de7_utc`, `de11_stan` | Sending time in UTC (MMDDhhmmss) and the trace number |
| `de14_expiry` | Expiry date in the order YYMM |
| `de18_mcc` | Merchant category code, added by the host |
| `de22_entry` | 05 contact chip, 07 contactless, 81 online (first two digits) |
| `de37_rrn` | Reference shared by every message of one payment |
| `de39_response`, `de38_approval` | Response code; approval code when approved |
| `de52_pin` | Present when an encrypted PIN was sent |
| `de90_original` | In a reversal: original MTI (4), STAN (6), DE 7 (10), acquirer ID (11), forwarding ID (11) |
| `tag_9F02_amount`, `tag_9F34_cvm`, `tag_9F36_atc` | From the chip: the amount it signed, how the cardholder was verified, its counter |

An empty cell means the field is not in the message. Tidewell's acquirer ID is 999101. Field numbers follow ISO 8583:1987; real networks have their own dialects, and those of UAESWITCH and Jaywan are not public. Everything is test data.

## Tasks

1. **Who answered?** List the final response code of each trace. Which codes did Tidewell's own host set, with no such answer from the network?
2. **T1 and T2.** Both cards are new and valid. What is wrong in each request?
3. **T3 and T4.** Both stories are about a PIN. In which one did the issuer do its job, and what is broken in the other?
4. **T5 and T6.** Compare the two legs in T5 and the two tills in T6. Which field changes?
5. **T7.** The customer paid in cash and has money on hold. What did the host do wrong, twice?
6. **T8.** Why does the hold survive the reversal? Write the correct DE 90.
7. **The report.** Eleven attempts were declined. How many would a report by response code blame on the issuer, and how many did an issuer decide on correct data?

## Hints

- **Task 2.** Two cards from T1 also appear at the tills. Compare DE 14 with what the chip sent.
- **Task 3.** List every PIN payment by terminal and result, then look at the terminal set-up.
- **Task 4.** The chip signs its own copy of the amount.
- **Task 5.** Compare messages 2 and 3 of T7, then look for an 0400.
- **Task 6.** Split DE 90 into its five parts and compare them with messages 2 and 4.

## Check yourself

The [page of this lab](https://elikalinn.com/resources/lab-iso-8583-trace-why-declined/) has a form that says which of your answers are wrong and gives a hint. The worked answers are in [`../solutions/iso-8583-trace-why-declined.md`](../solutions/iso-8583-trace-why-declined.md).
