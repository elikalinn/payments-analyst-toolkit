# Find the misrouted payments on co-badged Jaywan cards

A misrouted card payment is usually approved. The customer leaves with the goods, the receipt looks normal, and the only trace is a line in the wrong network's file. This lab gives you one week of payments and the configuration that routed them. Allow 60 to 90 minutes.

## The situation

In this lab's world Tidewell Payments, a fictional UAE acquirer, already routes Jaywan, the UAE's domestic card scheme, through UAESWITCH, the national switch run by Al Etihad Payments (AEP). On Monday 21 December 2026 product asks one question: "Are domestic Jaywan payments going where they should?" You have the scheme's range list, two copies of the range table, the routing rules, the terminal inventory and the payments of 14 to 20 December.

Little about Jaywan routing is public, so each requirement says where it comes from:

| Requirement | Status |
|---|---|
| A payment in the UAE on a Jaywan card, mono-badged or co-badged, goes through UAESWITCH | **Published**: AEP's stated principle |
| A co-badged card used outside the GCC runs on the partner network | **Published** for Visa; the lab applies it to Mastercard too |
| A co-badged card used in another GCC state | **Not published**: list it, do not judge it |
| "In the UAE" means merchant country AE, whatever the currency | Lab assumption |
| If a terminal picks the partner application, the host still routes to UAESWITCH, and the issuer accepts it | Lab assumption |
| A refund follows the network of its purchase | Lab assumption |
| A wallet token follows its own range | Lab assumption: no public rule for co-badged cards |

## The files

[Scheme list](scheme-list.csv) · [range table](range-table.csv) · [routing rules](routing-rules.csv) · [terminals](terminals.csv) · [transactions](transactions.csv) (CSV) · [all five in one workbook (.xlsx)](workbook.xlsx)

**Every range is test data.** Al Etihad Payments does not publish Jaywan's ranges: 9999xx numbers are placeholders, and the co-badged ranges were invented inside public test card numbers.

| File | How to read it |
|---|---|
| `scheme-list` | The lab's truth: which ranges are Jaywan, alone or with a partner |
| `range-table` | Copy `host` serves stores and wallets, copy `gateway` serves the web. The narrowest range containing the first eight digits wins |
| `routing-rules` | Read from the top; the first rule that fits decides. `PARTNER` is the other network on the card, `*` is any |
| `terminals` | What the inventory says is loaded: Jaywan's application identifier (AID) and contactless kernel |
| `transactions` | 901 rows. `app_selected`: what the terminal chose. `route`: the network used. `original_txn_id`: the purchase behind a refund |

## Tasks

1. **Measure.** Of all purchases in the UAE on Jaywan cards, tokens aside, what share went through UAESWITCH?
2. **Count.** How many purchases took a network other than the required one, in either direction?
3. **Tables.** Compare both copies with the scheme list. Two rows are wrong and one is missing.
4. **Rules.** Two rules send the remaining purchases astray. Which, and why did somebody write them?
5. **Refunds.** How many refunds did not follow their purchase? Which rule is responsible?
6. **Terminals.** In 68 domestic payments the terminal chose the partner application. Which terminal contradicts its inventory record?
7. **Fix and prove.** Correct the configuration and rerun the week. What can only AEP answer?

## Hints

- **Task 1.** Classify cards with the scheme list, never with the table you are auditing.
- **Task 2.** One group goes the other way: ordinary cards sent to UAESWITCH. Look at the declines.
- **Task 4.** Take one wrong payment and walk down the rules by hand.
- **Task 5.** Compare each refund's route with the route of `original_txn_id`, not with the requirement for a purchase.

## Check yourself

The [page of this lab](https://elikalinn.com/resources/lab-jaywan-routing-configuration/) has a form that says which of your answers are wrong and gives a hint. The worked answers are in [`../solutions/jaywan-routing-configuration.md`](../solutions/jaywan-routing-configuration.md).
