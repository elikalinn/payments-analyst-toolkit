# Reference tables

Four lookup tables from elikalinn.com as CSV files: UTF-8, comma, one header row. In Excel open them with *Data > From Text/CSV*, so that dashes and quotation marks are read correctly.

| File | Rows | What it holds | Checked | Page |
|---|---|---|---|---|
| [`mcc-uae.csv`](mcc-uae.csv) | 111 | Merchant category codes with the interchange segment for debit and prepaid cards in the UAE | 4 December 2026 | [Merchant category codes](https://elikalinn.com/resources/mcc-codes-uae/) |
| [`bank-transfer-codes.csv`](bank-transfer-codes.csv) | 415 | ISO 20022 status and reason codes of bank transfers | Edition 3Q2026, 1 December 2026 | [Transfer code lookup](https://elikalinn.com/resources/bank-transfer-code-lookup/) |
| [`uae-purpose-of-payment-codes.csv`](uae-purpose-of-payment-codes.csv) | 117 | Purpose of payment codes for transfers in and to the UAE | 26 December 2026 | [Purpose of payment codes](https://elikalinn.com/resources/uae-purpose-of-payment-codes/) |
| [`card-fees-uae-banks.csv`](card-fees-uae-banks.csv) | 247 | Card fees of 13 UAE banks, from their own tariffs | 26 December 2026 | [Card fees compared](https://elikalinn.com/resources/uae-bank-card-fees-compared/) |

An empty cell means that the page has no value there. The sources are listed on each page.

## mcc-uae.csv

| Column | Meaning |
|---|---|
| `code` | The code, or a range such as 3000-3350 for airlines with a code of their own |
| `title` | Description in Visa's wording; "…" marks words left out |
| `sector` | Group on the page |
| `uae_segment` | Interchange segment under Central Bank Notice 1998/2024, consumer debit and prepaid cards only |
| `note` | Scheme rules, limits and exceptions |
| `to_confirm` | `yes` in 6 rows: part of the row rests on press reports or on a point the notice leaves open |
| `page` | Page of the code, for 88 rows |

This is a selection for the UAE, not the full ISO 18245 list.

**Question: does this merchant's code give the reduced rate?**

1. Find the code and read `uae_segment`. Every segment except General has a rate of its own:

| Segment | MCCs | Rate | Cap per transaction |
|---|---|---|---|
| Government and Utilities | 4111, 4112, 4121, 4131, 4814, 4816, 4899, 4900, 9211, 9222, 9223, 9311, 9399, 9402, 9405 | 0.50% | AED 25.00 |
| Transport | 4784, 7523 | 0.50% | AED 25.00 |
| Petrol | 5541, 5542 | 0.50% | AED 25.00 |
| Education | 8211, 8220, 8241, 8244, 8249, 8299 | 0.65% | AED 32.50 |
| Real Estate | 6513 | 0.65% | AED 32.50 |
| Charity | 8398, 8661 | 0.65% | AED 1.00 |
| Exchange Houses | 6051 | AED 2.00 fixed | — |

2. For General the rate depends on the card and the channel:

| General segment | POS | E-commerce | Cap, POS | Cap, e-commerce |
|---|---|---|---|---|
| Consumer standard debit | 0.75% | 1.00% | AED 37.50 | AED 50.00 |
| Consumer premium debit | 1.00% | 1.00% | AED 50.00 | AED 50.00 |
| Consumer prepaid | 1.00% | 1.00% | AED 50.00 | AED 50.00 |

3. Compare `title` and `note` with what the merchant sells. The code has to describe the business; the rate follows from it.

An invented case: a training centre is registered as 5999. A course for AED 4,000 is paid at the counter with a consumer standard debit card. Under 5999, General, the interchange is 0.75%, or AED 30.00. Under 8299, Education, it is 0.65%, or AED 26.00. This is what the acquirer pays the issuer. Whether the merchant sees the AED 4.00 depends on the contract.

## bank-transfer-codes.csv

| Column | Meaning |
|---|---|
| `code` | Four characters, for example AC04 |
| `iso_name` | Name in the ISO list. 16 codes have two names, each with its list in square brackets |
| `iso_sets` | The lists that contain the code: status, rejection, return, recall and the answers to it |
| `meaning` | Plain explanation in the author's words, for 247 codes |
| `who_acts` | The usual case. The rules of your bank come first |
| `page` | Page about the code, for 175 codes |

All codes but one come from the ISO 20022 external code sets. ACCR stands in the message camt.029 itself. Codes without an explanation belong mostly to request-to-pay, electronic signatures and card tokens. Charge codes and ISO purpose codes are in the tool on the page, not in this file.

**Question: a statement line says `/RETN/AC16/`. What went wrong?**

AC16 is one of the codes with two names. `RETN` says that the payment was returned, so the name marked "reason of a return" applies: the account is under a court's control. In a status report with RJCT the same code would mean an invalid card number. Then read `who_acts`.

## uae-purpose-of-payment-codes.csv

| Column | Meaning |
|---|---|
| `code` | Three letters |
| `group` | Group on the page |
| `meaning` | What the code is for, in the author's words. It is shorter than the official explanatory notes. Companies are "related" from a holding of 10%, "not related" below it |
| `payer`, `payee` | Who pays whom, from the list of one UAE bank. Empty if that list does not say |
| `cross_border_only` | `yes`: one of the two accounts has to be outside the UAE |
| `aani` | Use in the instant payment system Aani. Yes: two bank lists agree. Varies: only one of them has it. No: neither |

The codes are those of a list that one bank published in July 2024 and described as provided by the Central Bank. Your bank's own list decides.

**Question: which codes may a transfer form offer to a private customer?**

Filter `payer` to Person and Anyone: 41 codes are left, and 21 of them have Yes under `aani`. SAL is not among them, because the payer of a salary is a company. A form may show the everyday codes first, but the Central Bank's rule tells institutions to give customers the full list, so the rest must stay within reach.

### Codes that were withdrawn

| Code | What happened |
|---|---|
| REM, MIS, STO, CBP | Deleted on 30 September 2017, says Emirates Islamic; files and standing orders with them are rejected. CBP is still in BNP Paribas's list |
| GDS | HSBC removed it from the codes accepted in its online channel for companies on 1 December 2018. It still appears in the 2024 list of the same bank and in those of BNP Paribas and NBF |

Old templates and standing orders are where withdrawn codes survive.

## card-fees-uae-banks.csv

One row for each bank and fee on the comparison page, in alphabetical order of the banks.

| Column | Meaning |
|---|---|
| `bank` | Name as on the page |
| `card` | credit, debit, or `not split` where the page does not separate them. Islamic covered cards count as credit |
| `fee` | Kind of fee |
| `as_shown` | The fee as the page shows it. "Not found" (37 rows): the line was not in the documents we could open. It does not mean that there is no fee |
| `amount`, `unit` | Filled in 149 rows where the fee is one plain figure. For the others read `as_shown` |
| `up_to` | `yes`: the bank prints the figure as a maximum |
| `minimum_aed` | Smallest fee in dirhams |
| `scheme_fee` | Whether the Visa or Mastercard fee is inside the figure or added to it. Empty: the document does not mention it, or the fee is of another kind |
| `vat` | included, excluded, not stated or not applicable. Empty for interest and minimum payment |
| `as_shown_with_vat` | Our sum with 5% VAT where the bank prints the price without it |
| `document`, `tariff_date`, `source_url` | The bank's document, its edition and address |
| `read_on` | Day on which we read it |
| `page` | Page with all fees of the bank |

Banks change their tariffs. Open the current document before a decision.

**Question: which of two tariffs is cheaper for a purchase of AED 1,000 in a foreign currency?**

Two invented rows:

| amount | unit | scheme_fee | vat | Fee |
|---|---|---|---|---|
| 2.5 | % | added, rate not printed | excluded | 25.00 + 1.25 VAT = AED 26.25, plus a scheme fee without a figure |
| 2.99 | % | added, about 1.15% | included | 29.90 + 11.50 = AED 41.40 |

Sorting by `amount` puts the first row ahead, but its total is unknown until the bank names the scheme fee. Compare rows only when `scheme_fee` and `vat` say the same, or do the sum first. The [foreign purchase cost calculator](https://elikalinn.com/resources/foreign-purchase-cost-calculator/) does it for the 13 banks.

## Rights

The selection, notes and explanations are under CC BY 4.0, like the rest of the documents here. Names of codes belong to ISO, Visa and Mastercard, and the banks' documents to the banks.
