# Templates

Office files with worked example rows. The examples show what a finished line looks like: replace or delete them.

| File | For | Method |
|---|---|---|
| [`card-brd-template.docx`](card-brd-template.docx) | Business requirements document for a card product or change | [Requirements for card projects](https://elikalinn.com/guides/requirements-for-card-projects/) |
| [`card-test-scenario-matrix.xlsx`](card-test-scenario-matrix.xlsx) | 36 end-to-end scenarios and a readiness checklist for a launch | [Testing and scheme certification](https://elikalinn.com/guides/testing-and-scheme-certification/) |
| [`merchant-onboarding-checklist.xlsx`](merchant-onboarding-checklist.xlsx) | Application data, checks and evidence, an illustrative risk score, monitoring after boarding | [Merchant onboarding and underwriting](https://elikalinn.com/guides/merchant-onboarding-underwriting/) |
| [`acquirer-migration-checklist.xlsx`](acquirer-migration-checklist.xlsx) | Changing an acquirer or gateway: baseline metrics, workstreams, cut-over, run-off, review after six months | [Changing acquirer or gateway](https://elikalinn.com/guides/changing-acquirer-or-gateway/) |

The field mapping and the terminal parameter table are in [`mappings/`](../mappings/). A business rule in the requirements document names the test case that proves it (RULE-01 → TC-AUT-02); keep the IDs, and the traceability survives.

## Business requirements document for a card product or change

**What it is for.** The BRD states what the business needs and why, without naming systems: those belong in the functional specification, parameter tables and interface specifications. Product owners sign it; compliance, operations, finance and security approve it; the processor builds on it.

**What is inside.** Each section opens with guidance in grey italics, then example rows:

- Document control, version history and approvals.
- Purpose and scope: business requirements with measurable results, scope, assumptions and constraints.
- Stakeholders with RACI roles, and the product passport: the promises made to the customer.
- Business rules with a source column (CBUAE clause, scheme rule, market rule or internal policy), parameter, owner and test.
- Process scenarios: a scenario card, exceptions with triggers and timers, and who may do what.
- Information requirements for alerts and statements, and non-functional requirements with numbers and measurement points.
- A regulatory and security checklist: CBUAE Consumer Protection Standards clauses 2.1.1.19, 2.1.1.44, 2.1.1.47, 5.1.1.38–5.1.1.39, 5.1.1.43, 5.1.1.47, 5.1.2.6, 6.1.2.5–6.1.2.6, 6.1.6.1–6.1.6.2, 8.1.2.5 and 8.1.3.7, the annexure on maximum fees, and PCI DSS v4.0.1.
- Open questions with owners, traceability to tests, a review checklist and a glossary.

**How to adapt it.** Delete the guidance and the shaded rows; keep the section numbers and ID prefixes. For a change to an existing product, fill the passport with the lines that change and still answer every checklist line, with a reason where it does not apply. For a credit card, use the annexure's credit-card fee lines. An Islamic bank adds clause 2.1.1.42: the Key Facts Statement discloses the Shari'ah basis and its internal Shari'ah committee's approval.

## End-to-end test scenario matrix

**What it is for.** Each scenario follows a transaction past "approved" to its last trace: hold, alert, clearing, settlement, accounting entries, statement, report, with expected results written as fields and amounts. Analysts write it, testers run it, process owners accept it in UAT, and the launch committee decides on its checklist.

**What is inside.**

- Scenarios: 36 rows covering approvals and declines (51, 55, 75, 54, 41), the PIN-free limit, timeout and reversal, stand-in, clearing mismatches, late and duplicate presentment, settlement to the fils, merchant payout with fee and VAT, voids, full and partial refunds, disputes with CBUAE deadlines, fees, SMS alerts, time zones, reconciliation breaks and security checks. Drop-down lists for area, priority and status; status cells change colour.
- Test cards: eight cards, one per rule branch.
- Readiness checklist: UAT entry and exit, go-live and pilot exit criteria with evidence and sign-off.
- Instructions, including defect severities.

**How to adapt it.** Keep scenario IDs aligned with your BRD. Replace the ISO 8583:1987 response codes with your network's and take Jaywan certification test cases from AEP's participant documents. Plan a test business day with expected totals computed in advance and run it twice, the second time across a weekend. After launch, keep the matrix as your regression suite.
