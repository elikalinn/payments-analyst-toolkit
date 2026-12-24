# Worked answers: audit a card range (BIN) table with ten planted faults

Tasks and data: [`labs/bin-table-audit`](../bin-table-audit/)

## Task 1

| Row | Fault | Effect |
|---|---|---|
| R01 | 222300 labelled Visa. Visa numbers start with 4; 2221 to 2720 is Mastercard | Sent to a network that does not know the card |
| R08 | American Express with 16 digits; R07 and R09 say 15 | Every card fails the length check |
| R12 | `active_from` 2027-12-01; the network file says 2026-12-01 | The row sleeps for a year |
| R34 | Low bound above the high bound | Matches nothing |

## Task 2

Five pairs. An overlap is a question, not yet a fault:

- **R37 and R38: the conflict.** Standard debit ends at 55555539 and prepaid starts at 55555530; the network file starts it at 55555540. Both rows are 20 wide, so the lower one wins and ten debit prefixes become prepaid.
- **R30 with R31 and R32.** R30 is a six-digit leftover from 2021 that covers all of 520082. It loses to the narrower rows, so it looks harmless until task 3.
- **R28 and R29.** An exact duplicate: harmless today, a trap when somebody edits one of them.
- **R42 and R43.** A UnionPay credit range inside a debit range. The network file has the same nesting: correct.

## Task 3

- **N19, 41111150 to 41111159**, UAE standard debit. No other row covers it: declined with 15.
- **N32, 52008260 to 52008269**, UK credit. The old row R30 catches it, so the card is approved as UAE standard debit. Nobody complains, and nobody finds it by looking at declines.

N34 and N38 also have no exact twin in the host table, but their rows exist with wrong bounds (R34 and R38).

## Task 4

**R20** says standard debit; N21 says prepaid. **R23** says GBR; N24 says ARE. Compare number by number, not row by row: expand every range to its eight-digit prefixes, find the winning row in each file and compare the attributes. That also finds the ten prefixes of R38 and the ten of N32.

## Task 5

There are 67 declines with 15, and the table caused 65 of them, AED 11,228.00:

| Fault | Declines | AED |
|---|---|---|
| R34, inverted bounds | 23 | 3,898.00 |
| N19, never loaded | 19 | 3,071.25 |
| R01, wrong network | 14 | 2,527.00 |
| R12, not yet active | 9 | 1,731.75 |

The other two, 41111193 and 41111197, are not in the network file either: the host was right. `network_routed` separates the causes: empty when the host found no row, Visa for R01. Add seven declines with 14 on R08, AED 1,669.75, and the table refused 72 payments. A search for 15 alone misses those seven.

## Task 6

**DCC:** 22 offers to UAE cards, all on R23. The reverse fault is quieter: 11 store payments with UK cards of N32 got no offer.

**Interchange,** approved payments:

| Row | Table says | Should be | Predicted | Right | Difference |
|---|---|---|---|---|---|
| R20, 30 payments | standard debit | prepaid | 48.48 | 55.39 | −6.91 |
| R38, 17 payments | prepaid | standard debit | 31.10 | 26.16 | +4.94 |

The difference comes only from stores: online, both products carry 1.00%. Net, it is AED 1.97 for the day. Two opposite errors nearly cancel, so a check on the total would pass. N32 is worse in kind: the table predicts a UAE debit fee for a UK credit card, which the notice does not cover.

## Task 7

**Tonight:** R34, N19, R01, R12 and R08, which refuse customers. **Then** R23, because a UAE cardholder is offered conversion at home, and R30 together with N32: load the missing row before deleting the old one. **Then** R38 and R20, and the duplicate R29. That makes ten faults, counting R30 and N32 as one.

**Checks before the next load:** bounds and dates valid; first digits agree with the network; every prefix of the network file resolves to the same network, product, country and length; no host prefix that the network file does not know (R30 adds 40); every overlap is on a signed list. Replay yesterday's transactions through the new table and compare the outcomes.

## What this looks like at work

A range table seldom has a clean file to compare it with: the networks' files arrive on different days and in different formats, and several copies drift apart in the host, gateway, fraud engine and reports. Start from declines, because they are loud, then look for what was approved wrongly. When two sources disagree and neither is official, ask the network. For Jaywan, that is the only option.

## Sources

- Central Bank of the UAE. New Interchange Reimbursement Fee Structure for Consumer Debit and Prepaid Cards in the UAE, Notice 1998/2024, 17 April 2024 (copy published by ADIB). https://www.adib.com/en/SiteAssets/BBD/merchant-services/New-IRF-Structure-April-2024-Issued-by-notice-1998.2024.pdf
