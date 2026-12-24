# Mapping specifications

A mapping specification is the contract between two systems, field by field: where each value comes from, in what format, under which rule, and what breaks if it is wrong.

| File | What it maps |
|---|---|
| [`iso8583-field-mapping-spec.xlsx`](iso8583-field-mapping-spec.xlsx) | Template: authorisation request 0100 and response 0110 from an acquirer host to a network switch |
| [`terminal-parameter-table.xlsx`](terminal-parameter-table.xlsx) | Template: every value that decides how one terminal profile behaves |
| [`softpos-interface-field-mapping.xlsx`](softpos-interface-field-mapping.xlsx) | Filled example from a fictional project that turns a phone into a card terminal: 8 interfaces, 34 fields, 16 parameters, 10 device events. It is file 06 of the project pack in the [SoftPOS case study](https://elikalinn.com/resources/case-softpos-launch-project/); the documents it refers to by number are there |

## ISO 8583 field mapping specification

**What it is for.** The contract between two systems, field by field: for each field of the receiving message, where its value comes from, in what format, under which rule, with an example. Analysts write it, host developers build from it, testers take negative tests from its "If wrong" column, and operations read incidents with it.

**What is inside.**

- Field mapping: 28 rows for an authorisation request 0100 and response 0110 from the acquirer host to the network switch, from the MTI and bitmap to DE 64, each with source, rule, example, M/C/O, cost of an error, owner and test ID. Values follow the guide: AED 126.50, MCC 5411, STAN 004512, RRN 632714004512, approval code 512834, card 476173******0010.
- Consistency checks: data that arrives twice and must agree, such as DE 4 and chip tag 9F02.
- Response codes: 20 ISO 8583:1987 codes with the issuer check behind each, cashier and cardholder texts, and a column for your network's code. Retry advice per code is in [card response codes](https://elikalinn.com/resources/card-response-codes/).
- Instructions and a change log.

**How to adapt it.** Make one copy per leg and message pair, with the dialect and specification version in row 2. The examples use a generic ISO 8583:1987 dialect; UAESWITCH and Jaywan specifications are not public, so take fields from your network's document, private fields subfield by subfield; formats of all 128 fields are in [ISO 8583 data elements](https://elikalinn.com/resources/iso-8583-data-elements/). A row with an empty "If wrong" cell is not finished.

## POS terminal parameter table

**What it is for.** The single source of truth for one terminal profile: every value that decides how the device behaves, with tag, source, owner, the cost of an error and the test that proves it. The acquirer's analyst writes it; terminal management loads it into the TMS.

**What is inside.**

- Parameters: 23 rows for an illustrative Dubai café accepting Jaywan, Visa, Mastercard and UnionPay, from merchant IDs and MCC 5814 to application identifiers, CA keys, action codes, a zero floor limit, no PIN up to AED 500.00 inclusive, refund limits, keys, the TMS download window and a backup SoftPOS phone. Each row records its layer (template, profile, terminal or keys) and a status; Jaywan values, which are not public, are "Owed by scheme document".
- Boundary tests: 13 tests at each limit, tap and chip, with a result column per kernel.
- Keys: where each key lives, who owns it, how it is loaded and what breaks without it.
- Instructions and a change log tied to TMS versions.

**How to adapt it.** One copy per merchant profile. Name the source document and version on every row; never guess a scheme value. Kernel limits sit in minor units, and three-decimal currencies turn 500 into 50 or 5,000. Set the PIN-free boundary per each kernel's comparison rule, then test 500.00 and 500.01 on every kernel.
