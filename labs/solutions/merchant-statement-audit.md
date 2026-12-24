# Worked answers: audit a merchant statement against contract and transactions

Tasks and data: [`labs/merchant-statement-audit`](../merchant-statement-audit/)

## Task 1

Yes: lines 1 to 16 add up to AED 357,055.06, exactly line 17. Every error is inside a line.

## Task 2

Lines 1 to 3 agree with the records: 2,449 sales for AED 374,100.00, 38 refunds and 4 chargebacks. The six MDR bases add up to AED 375,920.00, which is **AED 1,820.00** and 11 items more than the sales. Something other than a sale is being charged.

## Task 3

| Group | Statement base | Your base | Difference |
|---|---|---|---|
| UAE debit and prepaid, store | 95,720.00 | 110,760.00 | −15,040.00 |
| International, store | 45,160.00 | 30,120.00 | +15,040.00 |
| UAE credit, store | 91,500.00 | 89,680.00 | +1,820.00 |

The three online groups agree. **AED 15,040.00 is exactly the 186 store sales on UAE prepaid cards**: Tidewell billed them as international. **AED 1,820.00 is exactly the 11 refunds on UAE credit cards in stores**, which were added to the sales instead of being left out.

## Task 4

**AED 5,616.20**, against AED 5,834.80 billed.

| Cause | Contract | Effect, AED |
|---|---|---|
| Prepaid cards at 2.30% instead of 0.95% and, from 15 October, 0.85% | K01, K02 | +211.20 |
| The cut to 0.85% from 15 October not applied to debit cards: 52,200.00 at 0.10% | K02 | +52.20 |
| MDR on refunds: 1,820.00 at 1.60% | K08 | +29.12 |
| International online at 2.30% instead of 2.60%: 24,640.00 at 0.30% | K07 | −73.92 |
| **Net** |  | **+218.60** |

The last line is the error in Dunebrook's favour: Tidewell used the store rate for web sales.

## Task 5

- **Online authorisation fee:** 589 sales at AED 0.10. Correct.
- **Terminal rental:** 14 billed, 12 due. D203 went back on 28 September and D104 on 9 October. Overcharge AED 90.00.
- **Chargeback fee:** 5 billed, 4 cases in the records and on line 3. Overcharge AED 75.00.
- **PCI programme fee:** waived until 31 March 2027. Overcharge AED 149.00.

## Task 6

The reserve is right: 5% of AED 143,540.00 of online sales is AED 7,177.00. The VAT is not. AED 711.24 is 5% of the billed fees **plus the reserve held**: 7,047.70 + 7,177.00. A reserve is the merchant's own money kept back for a time, not a fee, and the contract puts VAT on fees only. That adds AED 358.85. On the corrected fees of AED 6,515.10, VAT is **AED 325.76**, so the line is AED 385.48 too high.

## Task 7

|  | Billed | Correct | Difference |
|---|---|---|---|
| MDR | 5,834.80 | 5,616.20 | 218.60 |
| Fixed fees | 1,212.90 | 898.90 | 314.00 |
| VAT | 711.24 | 325.76 | 385.48 |
| **Total** | **7,758.94** | **6,840.86** | **918.08** |

The correct net payable is AED 357,973.14, and **Tidewell owes AED 918.08**. That is about 12% of what was billed in fees and VAT, and seven of the eight causes will repeat every month until somebody changes the set-up. The largest is the VAT base, on a line that merchants seldom recompute.

## Task 8

One line per cause: statement line, contract term, transaction list, amount. Report the AED 73.92 too. The acquirer will find it, and a claim that hides it loses the reader's trust.

The files cannot prove three things: how Tidewell tagged each card (ask for its transaction-level billing file), which case was charged twice (ask for the five case numbers), and whether AED 5,157.50 is the right reserve release (check it against the July statement). Ask also since when each error has run. The rate cut dates from October; others, such as the VAT base, may be older.

## What this looks like at work

Real contracts leave more room for argument: whether a refund earns a fee, which date decides the rate, how each line is rounded. When the contract is silent, that is a question, not an overcharge. Start with the bases, because a wrong base hides behind a right rate. Repeat the check in the month after any change of rate, terminals or card mix.
