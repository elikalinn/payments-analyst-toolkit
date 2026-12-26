# Card payment test case library

322 test cases in 13 areas for card acceptance and issuing projects. It is a library to choose from, not a test plan and not a certification script.

| File | Rows | Use |
|---|---|---|
| [`card-payment-test-case-library.xlsx`](card-payment-test-case-library.xlsx) | One per case | Read, filter, choose; test data, parameters and rule sources are on their own sheets |
| [`card-payment-test-case-library-jira.csv`](card-payment-test-case-library-jira.csv) | One per case | Jira CSV import |
| [`card-payment-test-case-library-xray.csv`](card-payment-test-case-library-xray.csv) | One per step | Xray Test Case Importer |

Full page with the sources: [elikalinn.com/resources/card-payment-test-case-library](https://elikalinn.com/resources/card-payment-test-case-library/)

## What a case contains

Each case has a result for five places: the terminal or web page, the acquirer or gateway, the network or token service, the issuer and the back office. "Not involved" means there is nothing to look at. "No message for this attempt arrives" is a check in itself: open the log and do not find the request.

| Column | How to read it |
|---|---|
| Priority and reason | High: money, a scheme or regulatory rule, or acceptance of all cards is at risk. Medium: one product, channel or report. Low: rare, or easy to work around |
| Type | Positive: the normal path. Negative: something must be refused or found. Boundary: both sides of a limit. Recovery: a fault and the way back |
| Run by | Who can run it with own systems and a simulator: acquirer, issuer, gateway, ATM owner, or both banks |
| Test data | IDs of 23 test cards and devices and 16 places, described on their own sheet |
| Fields to check | ISO 8583 data elements (DE) and chip tags that prove the result |
| Parameters to set | Keys of your own settings that the result depends on |
| Rule source | Rule and clause, or "Practice" where no public rule was found |
| Automation hint | The simplest way to run the case without a person at a terminal |

Two sheets support the list. **Parameters** names 73 values, such as the fallback setting of a terminal or the route of on-us payments. A result that depends on one says "per configuration" and gives the key. If the value is not recorded, the case is blocked, not passed. **Traceability** lists each rule with the cases that rest on it: when Visa changes a time limit, that row is your retest list.

## Coverage

| Area | Cases | Positive | Negative | Boundary | Recovery | High priority |
|---|---|---|---|---|---|---|
| Jaywan acceptance | 22 | 7 | 6 | 3 | 6 | 12 |
| Co-badged routing | 21 | 10 | 8 | 2 | 1 | 9 |
| Contactless and CVM limits | 24 | 6 | 10 | 6 | 2 | 6 |
| Chip and fallback | 26 | 4 | 16 | 2 | 4 | 9 |
| 3-D Secure | 25 | 8 | 10 | 1 | 6 | 11 |
| Voids, reversals, refunds and time-outs | 34 | 7 | 12 | 5 | 10 | 15 |
| Partial approval | 15 | 5 | 6 | 3 | 1 | 5 |
| Dynamic currency conversion | 19 | 8 | 6 | 4 | 1 | 6 |
| Wallets and tokens | 27 | 13 | 8 | 2 | 4 | 9 |
| Stored credentials (CIT and MIT) | 28 | 10 | 11 | 5 | 2 | 8 |
| ATM | 23 | 5 | 8 | 3 | 7 | 6 |
| Disputes | 23 | 8 | 6 | 8 | 1 | 10 |
| Clearing, settlement and reconciliation | 35 | 8 | 12 | 9 | 6 | 9 |
| **Total** | **322** | **99** | **119** | **53** | **51** | **115** |

CVM is the cardholder verification method. CIT and MIT are payments started by the cardholder and by the merchant. 174 cases cite a public rule or specification; the other 148 follow the mechanics in the guides on elikalinn.com.

## Choosing a subset

Running all 322 is rarely right. Start with the 19 cases marked as the smoke set, at least one per area, then filter:

| Project | Filter | Cases |
|---|---|---|
| Terminal release or Jaywan rollout, acquirer | Areas JWA, COB, CTL and CHP; run by acquirer or both | 73 |
| New card product, issuer | Run by issuer or both | 134 |
| New gateway or checkout | Run by gateway | 53 |
| ATM software change | Area ATM | 23 |

Then remove what your product does not do, such as currency conversion or cash back, and set column Selected to N; sheet Coverage counts what is left per area. Take High first. For each requirement without a case, write one: the library knows schemes and mechanics, not your product.

## Importing

**Jira.** Map Summary, Issue Type, Priority, Description and the four Labels columns. The description holds the whole case. The type is "Task"; change it if your project has a test type.

**Xray.** In the Test Case Importer choose UTF-8, comma as the column delimiter and semicolon as the list delimiter. Its documentation makes Issue Id, Summary and Test Type mandatory and groups rows by Issue Id. Each case has its actions first, then one check per party, so a failed step shows where the case failed. The importer takes up to 1,000 issues at a time.

The files were checked for unique IDs, empty cells, near-duplicates, valid CSV and equal content in all three. **Neither import was tried on a live Jira.** Test it with five cases. Card and place IDs such as C05 or T01 are explained only in the workbook.

## Limits

- **Jaywan.** Al Etihad Payments gives its rules, codes and message formats to participants only. 53 cases carry the note "Confirm against the AEP specification", and some stay blocked until you have the document.
- **Not a certification script.** Schemes have their own mandatory tests; see [testing and scheme certification](https://elikalinn.com/guides/testing-and-scheme-certification/).
- **Editions.** Visa rules of 24 October 2026, Mastercard Transaction Processing Rules of 9 June 2026, Mastercard Chargeback Guide of 19 May 2026; the rest are on sheet Traceability. Clauses are paraphrased.
- **Test values.** Timers, limits and amounts are illustrative unless a rule stands beside them. The AED 500 limit without verification is from Visa's table for the UAE; no central bank text was found. Since 26 December 2026 case CTL-005 checks that a tap has no maximum amount, because Visa and Mastercard allow none at a POS terminal; the first version tested an AED 5,000 maximum.
- **Not covered:** load, penetration tests, card production, transit aggregation, instalment plans and Aani.
