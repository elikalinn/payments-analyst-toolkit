# Payments analyst toolkit

Working files for business analysts, testers and product people on card payment projects: test cases, SQL practice, labs with data, process diagrams, field mappings and document templates. The examples are set in the United Arab Emirates, including the domestic card scheme Jaywan; most of the mechanics are the same anywhere ISO 8583 and EMV are used.

Everything here comes from [elikalinn.com](https://elikalinn.com/), where each file has a page that explains the method behind it.

## What is inside

| Folder | What you get | Page with the explanation |
|---|---|---|
| [`test-cases/`](test-cases/) | 322 card payment test cases in 13 areas, as a workbook and as CSV files for Jira and Xray | [Test case library](https://elikalinn.com/resources/card-payment-test-case-library/) |
| [`sql/`](sql/) | A month of a fictional acquirer in nine tables, 20 tasks, 20 solutions | [SQL for payments analysts](https://elikalinn.com/resources/sql-for-payments-analysts/) |
| [`labs/`](labs/) | 8 investigations with data: a falling approval rate, a reconciliation gap, a wrong card range table and others. Worked answers are in a separate folder | [Resources, "Practice labs with data"](https://elikalinn.com/resources/) |
| [`diagrams/`](diagrams/) | 12 process diagrams for draw.io, with SVG copies | [Card payment process diagrams](https://elikalinn.com/resources/card-payment-process-diagrams/) |
| [`bpmn/`](bpmn/) | Ten card processes as BPMN 2.0 files, plus a practice model with six mistakes | [BPMN card process library](https://elikalinn.com/resources/bpmn-card-process-library/) |
| [`mappings/`](mappings/) | An ISO 8583 field mapping, a terminal parameter table and a filled interface mapping of a SoftPOS project | [Templates](https://elikalinn.com/resources/templates/) |
| [`templates/`](templates/) | A business requirements document, an end-to-end test matrix and two checklists | [Templates](https://elikalinn.com/resources/templates/) |
| [`api/`](api/) | An OpenAPI description of a fictional payment gateway, a Postman collection and a local mock server | [API testing for payment analysts](https://elikalinn.com/guides/api-testing-for-payment-analysts/) |
| [`metrics/`](metrics/) | A dictionary of payment metrics: definition, numerator, denominator, exclusions | [Payment metrics and reporting](https://elikalinn.com/guides/payments-metrics-and-reporting/) |
| [`requirements/`](requirements/) | 256 requirements for card acquiring in 16 modules, each with its source and a way to test it | [Requirements library](https://elikalinn.com/resources/acquiring-requirements-library/) |
| [`system-specification/`](system-specification/) | A worked system specification of an acquirer: data model, states, interfaces, API, events, decisions | [System specification example](https://elikalinn.com/resources/acquirer-system-specification/) |
| [`reference/`](reference/) | Four lookup tables as CSV: 111 merchant category codes, 415 bank transfer codes, 117 UAE purpose of payment codes and the card fees of 13 UAE banks | [Category codes](https://elikalinn.com/resources/mcc-codes-uae/), [transfer codes](https://elikalinn.com/resources/bank-transfer-code-lookup/), [purpose codes](https://elikalinn.com/resources/uae-purpose-of-payment-codes/), [card fees](https://elikalinn.com/resources/uae-bank-card-fees-compared/) |
| [`exam-practice/`](exam-practice/) | 815 practice questions for the CCBA® and CBAP® exams with explanations, as CSV and JSON | [Exam trainer](https://elikalinn.com/resources/cbap-ccba-exam-trainer/) |

## Ten minutes to something useful

Download the repository (green button **Code**, then **Download ZIP**) and unpack it. You do not need Git. Then take one of these:

1. **You have a test plan to write.** Open [`card-payment-test-case-library.xlsx`](test-cases/card-payment-test-case-library.xlsx), sheet *Cases*. Filter *Run by* to your role and *Smoke set* to Yes. That is a first pass; add areas from there.
2. **You want to practise SQL on payments data.** Open [`payments-sql-practice.sqlite`](sql/payments-sql-practice.sqlite) in the free [DB Browser for SQLite](https://sqlitebrowser.org/), go to the *Execute SQL* tab and take task 1 from [`tasks.md`](sql/tasks.md). Your result should show 24,786 approved purchases.
3. **You need a diagram for a specification.** Open a `.drawio` file from [`diagrams/`](diagrams/) at [diagrams.net](https://www.diagrams.net/) and change the texts to your system names.
4. **You want to know whether you can find a fault.** Take the [trace lab](labs/iso-8583-trace-why-declined/): eight declined payments, 61 messages, 45 to 60 minutes. Write your answers down before you open [`labs/solutions/`](labs/solutions/).

## Before you rely on it

- **The data is invented.** Tidewell Payments, Dunebrook Markets and every other merchant, vendor, customer and amount in the data are fictional. Card numbers are masked, or are the first digits of public test numbers. The tables in `reference/` are different: they hold published codes and the published fees of real banks, with the date on which they were read.
- **Jaywan and UAESWITCH specifications are not public.** Where a value belongs to them, the files say so. Ranges starting with 9999 are placeholders.
- **Rules change.** Scheme and Central Bank rules are paraphrased from the editions named in each file or on its page. Read the current text before you sign anything.
- **Not a certification script.** Schemes have their own mandatory tests.

This is independent work. It is not affiliated with or endorsed by any card scheme, bank, regulator or vendor. Names of schemes and products belong to their owners.

## Licence

| What | Licence |
|---|---|
| Documents, diagrams, data, test cases, templates and texts | [Creative Commons Attribution 4.0 International](LICENSE) (CC BY 4.0) |
| Code: `.py`, `.sql` and `.yml` files | [MIT](LICENSE-CODE) |
| Practice questions and case studies in `exam-practice/` | [Terms of the book they come from](exam-practice/README.md#terms): free to read and share with attribution, not for resale |

You may use, change and share the files under the first two licences, also in commercial work. Inside your own organisation no credit line is needed. If you publish them or a version of them, name the source, link to the licence and say what you changed:

> Based on the payments analyst toolkit by Eli Kalinn, elikalinn.com, CC BY 4.0

On a diagram, "Diagram: elikalinn.com" is enough. Files that say "free to use with attribution" mean the same thing. For the templates and the test case library the site says that attribution is appreciated; that wording still applies to them.

The licences cover the files in this repository. They do not cover the books, articles and other pages of elikalinn.com.

## Found a mistake?

[Open an issue](../../issues/new/choose). Corrections with a public source are the most useful contribution; [CONTRIBUTING.md](CONTRIBUTING.md) says what helps. What changed and when is in [CHANGELOG.md](CHANGELOG.md).

Written by [Eli Kalinn](https://elikalinn.com/), payments business analyst.
