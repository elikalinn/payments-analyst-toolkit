# Audit a merchant statement against contract and transactions

A merchant statement can be correct in every sum and wrong in what it sums. Checking the total proves only that the acquirer can add. This lab gives you the other side: the contract, your own sales records and one month to rebuild, line by line. Allow 60 to 90 minutes with a spreadsheet, SQL or Python.

## The situation

Dunebrook Markets, a fictional UAE grocery chain, runs three neighbourhood stores and a web shop on one agreement with its acquirer, the fictional Tidewell Payments. The statement for October 2026 is dated 2 November. The contract allows objections for 60 days, so the last day is 1 January 2027. Today is 24 December.

Eight errors are planted. One of them is in Dunebrook's favour.

## The files

[Statement](statement.csv) · [contract](contract.csv) · [terminals](terminals.csv) · [transactions](transactions.csv) (CSV) · [all four in one workbook (.xlsx)](workbook.xlsx)

| File | Rows | How to read it |
|---|---|---|
| Statement | 17 | `base_aed`: the turnover a rate was applied to. Deductions are negative |
| Contract | 15 | The fee schedule, with dates and notes. Treat it as correct |
| Terminals | 14 | Dunebrook's own list, with the date each terminal was returned |
| Transactions | 2,491 | Sales, refunds and chargebacks. Amounts are positive; `type` gives the direction. `reference`: the original sale of a refund, or the case number of a chargeback |

MDR is the merchant discount rate, the percentage charged on card sales. All rates and fees are invented for the exercise and are not market prices. There are no card numbers.

## Tasks

1. **Add it up.** Does the statement's net payable follow from its own lines?
2. **Compare the turnover.** Do sales, refunds and chargebacks agree with your records? Now add up the six MDR bases. What do you notice?
3. **Rebuild the bases.** Group your sales as the contract does. Which groups differ, and which cards explain it?
4. **Recompute the MDR.** What should October have cost under the contract?
5. **Fixed fees.** Check the four fee lines below the MDR.
6. **VAT and reserve.** Is VAT charged on the right amount?
7. **Settle it.** What is the correct net payable, and how much does Tidewell owe?
8. **Write the claim.** Say which evidence supports each line, and what these files cannot prove.

## Hints

- **Task 2.** MDR is charged on sales only, so the six bases should add up to line 1.
- **Task 3.** Subtract your base from the statement's base for each group. Two differences are equal and opposite.
- **Task 4.** Read the validity dates in the contract, not only the rates. Every group total here gives whole fils, so there is no rounding to argue about.
- **Task 6.** Divide the VAT line by 5% and ask which amounts add up to the result.

## Check yourself

The [page of this lab](https://elikalinn.com/resources/lab-merchant-statement-audit/) has a form that says which of your answers are wrong and gives a hint. The worked answers are in [`../solutions/merchant-statement-audit.md`](../solutions/merchant-statement-audit.md).
