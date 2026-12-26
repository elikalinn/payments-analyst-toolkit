# SQL practice: one month of a fictional acquirer

20 tasks on nine tables, from "how many approvals in November?" to "why does the payout not match the scheme?".

| Path | What it is |
|---|---|
| [`payments-sql-practice.sqlite`](payments-sql-practice.sqlite) | The database, ready to open |
| [`tasks.md`](tasks.md) | The tasks with hints and a value to check yourself against |
| [`solutions/`](solutions/) | One `.sql` file per task, and what each result tells the business |
| [`data/`](data/) | The same nine tables as CSV, for any other database |
| [`schema.sql`](schema.sql) | The `CREATE TABLE` statements |
| [`build_db.py`](build_db.py) | Builds the database again from the schema and the CSV files; standard library only |

## Start

Open the `.sqlite` file in [DB Browser for SQLite](https://sqlitebrowser.org/), tab *Execute SQL*, or on the command line:

```
sqlite3 sql/payments-sql-practice.sqlite < sql/solutions/01-november-counted-in-dubai-time.sql
```

Without SQLite installed, Python is enough:

```
python sql/build_db.py --run sql/solutions/01-november-counted-in-dubai-time.sql
```

## The data

**Everything is invented.** Tidewell Payments is the fictional UAE acquirer of the case studies on elikalinn.com, and Dunebrook Markets its grocery chain. The dataset covers 60 merchants in all seven emirates, 149 terminals and one month: authorisations from 1 November 2026 00:00 to 1 December 2026 03:59, Dubai time, with the clearing, settlement, payouts and disputes that follow from them, as at Monday 7 December 2026. It is a sandbox, not the [case study](https://elikalinn.com/resources/case-jaywan-acceptance-acquirer/) itself: here Tidewell already routes domestic Jaywan transactions to Jaywan, a project the case study plans for 2027.

**Card data.** Card numbers are masked, and their first six digits come from public test card numbers; the issuer country and card product attached to each test range are assigned for the exercise. Al Etihad Payments does not publish Jaywan's ranges, so the Jaywan ranges 999901 to 999912 are placeholders: no real card starts with them. A `pan_token` stands in for the full card number, so the same card can be followed across tables.

**Values follow the reference pages on elikalinn.com.** Response codes are those of [card response codes](https://elikalinn.com/resources/card-response-codes/), merchant category codes come from [MCC codes in the UAE](https://elikalinn.com/resources/mcc-codes-uae/) and dispute reason codes from [dispute reason codes](https://elikalinn.com/resources/dispute-reason-codes/). Interchange is computed, not invented: on UAE consumer debit and prepaid cards it follows CBUAE Notice 1998/2024 exactly as the [interchange calculator](https://elikalinn.com/resources/interchange-calculator/) applies it, and the dataset applies the notice to Jaywan debit and prepaid cards too. Credit cards and foreign cards carry no interchange (NULL), because their rates are set by the schemes and are not reproduced here. Scheme fees are one illustrative rate of 0.10% for all three networks, not anyone's tariff: real scheme fees are contract terms, and Jaywan's are not public. Currency conversion at the till (DCC) appears only for US dollar and Saudi riyal cards, at rates held fixed for the month: the dirham's peg of 3.6725 to the dollar, and 0.97816 dirhams to the riyal, the Central Bank's published rate of 1 September 2026. The 3% conversion margin is illustrative.

**The month contains planted problems**, each with an exact count. The tasks find them; the counts are not listed here, so you can find them yourself first.

**The clock and the calendar.**

- Timestamps that end in `_utc` are UTC. Dubai is UTC+4 all year, with no daylight saving.
- Dates such as `clearing_date`, `settlement_date` and `payout_date` are Dubai business dates. Business days are Monday to Friday; 2 and 3 December 2026 are UAE public holidays.
- Terminals close their batch at 22:00 Dubai time, so a sale at 22:30 belongs to the next day's batch. The batch makes the 23:00 clearing cycle, and the network settles on the next business day. These are the illustrative rules of the dataset, in the spirit of the [settlement calendar](https://elikalinn.com/resources/uae-settlement-calendar/); real cut-offs are each network's own.
- Merchants on cycle `S+0` are paid on the settlement day, merchants on `S+1` on the next business day.

**Amounts are integers in minor units**: `12550` is AED 125.50. Divide by `100.0`, not `100`, or SQLite will do integer division and drop the fils.

## Schema

![Nine tables of the practice dataset and how they join](schema.png)

| Table | Rows | One row is | Joins |
|---|---|---|---|
| `merchants` | 60 | A merchant outlet or web shop: MCC, emirate, pricing, payout cycle | — |
| `terminals` | 149 | A terminal: model P1 (Android), P2 (countertop, chip only), P3 (portable), S1 (SoftPOS, tap only) or ECOM (payment page) | `merchant_id` |
| `card_ranges` | 16 | A six-digit card range: brand, Jaywan flag, co-badge partner, issuer country, product | — |
| `interchange_rules` | 35 | A row of CBUAE Notice 1998/2024: section A by MCC, section B by product and channel | `mcc`, `product`, `channel` |
| `authorisations` | 27,120 | A request and its response: 0100 purchase or refund, 0400 reversal | `terminal_id`, `bin6`, `original_auth_id` |
| `presentments` | 24,800 | A clearing record sent to Visa, Mastercard or Jaywan; refunds have processing code 20 | `auth_id` (may be NULL), `merchant_id`, `terminal_id`, `bin6` |
| `scheme_settlement` | 69 | What one network settled with Tidewell on one business day | `network`, `settlement_date` |
| `merchant_payouts` | 1,268 | What Tidewell paid one merchant from one settlement date | `merchant_id`, `settlement_date` |
| `disputes` | 59 | A dispute case on a clearing record | `clearing_id` |

Every column is described in [`data/README.md`](data/README.md).

## Common interview traps

- **NULL in joins and filters.** After a `LEFT JOIN`, test the right-hand key with `IS NULL`; a `WHERE` condition on a right-hand column turns the left join back into an inner join. `col <> 'x'` and `col = 'x'` both fail for NULL, so NULLs vanish from both halves of a split (tasks 7, 8, 19).
- **Double counting after joins.** A join repeats the parent row for every child row: sum amounts at the level they belong to, or aggregate each table first and join the totals (tasks 6, 20).
- **Time zones and cut-offs.** A day in UTC is not a day in Dubai, and a sale at 22:30 belongs to the next batch. Say which clock and which cut-off a report uses (tasks 1, 5, 15).
- **Amounts in minor units.** `amount / 100` in SQLite is integer division; write `amount / 100.0`. A DCC sale has two amounts in two currencies (tasks 3, 17).
- **Refunds as negatives.** Refunds carry positive amounts with processing code 20. Net turnover is purchases minus refunds: `SUM(CASE WHEN processing_code = '20' THEN -amount ELSE amount END)`.
- **Reversals are not refunds.** A reversal cancels an authorisation before clearing; a refund is a new credit after it. Exclude 0400 rows from approval rates (tasks 1, 12).

On [the page](https://elikalinn.com/resources/sql-for-payments-analysts/) you can run queries in the browser without installing anything.
