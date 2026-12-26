# Changelog

Dates are the days of release. IDs of test cases, tasks and labs stay the same between versions.

## 1.4.0 (2026-12-26)

- New folder `reference/`: four lookup tables as CSV files. 111 merchant category codes with their interchange segment in the UAE, 415 status and reason codes of bank transfers, 117 UAE purpose of payment codes, and the card fees of 13 UAE banks.
- New folder `exam-practice/`: 815 practice questions for the CCBA® and CBAP® exams with explanations and 9 case studies, as CSV and JSON. This folder has terms of its own: free to share with attribution, not for resale.

## 1.3.0 (2026-12-26)

- New folder `requirements/`: 256 requirements for card acquiring in 16 modules, as a workbook, a CSV file and a CSV file for Jira.
- New folder `system-specification/`: a worked example of a system specification for a card acquirer, with a data model, sample data, life cycles, interfaces, an OpenAPI description, events and a decision log.
- Dispute rules now follow the Mastercard Chargeback Guide of 19 May 2026. Test cases, the evidence lab and the diagrams were checked against it. Mastercard took the guide off its public page in September 2026, so the links lead to its rules page.
- Test case library: the check on the size of a contactless payment is corrected. Visa and Mastercard allow no upper limit in the reader; the limit without a PIN is a separate value.
- Corrected values in the terminal parameter table, the merchant onboarding checklist, the acquirer migration checklist and one definition in the metric dictionary.

## 1.2.0 (2026-12-24)

- New folder `api/`: OpenAPI description of a fictional payment gateway, a Postman collection with 40 requests and a mock server in one Python file.
- New folder `metrics/`: a dictionary of 30 payment metrics, each with a definition and SQL.

## 1.1.0 (2026-12-24)

- New folder `bpmn/`: ten card processes in BPMN 2.0, draw.io, SVG and PNG, and a practice model with six mistakes and its correction.

## 1.0.0 (2026-12-24)

First public version.

- Test case library: 322 cases in 13 areas, workbook, Jira CSV and Xray CSV.
- SQL practice: nine tables as SQLite and CSV, 20 tasks with solutions.
- 8 labs with data; worked answers in `labs/solutions/`.
- 12 process diagrams in draw.io and SVG, eight of them also in PNG.
- Mapping specifications: ISO 8583 fields, terminal parameters, interfaces of a SoftPOS project.
- Templates: business requirements document, end-to-end test matrix, merchant onboarding checklist, acquirer migration checklist.
