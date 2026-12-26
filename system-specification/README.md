# System specification of a card acquirer: a worked example

Tidewell Payments is a fictional acquirer. This is the specification of its back office: 37 entities, six life cycles, 20 interfaces, 30 events, 26 non-functional requirements and 12 decisions. The documents describe the same system, and the sample data runs through all of them.

| Part | File |
|---|---|
| Data model and sample data, SQLite | [schema](acquirer-spec-data-model.sql), [sample data](acquirer-spec-sample-data.sql) |
| Data dictionary: owner, retention, card data, every field | [xlsx](acquirer-spec-data-dictionary.xlsx) |
| Diagrams for draw.io | [model](acquirer-spec-data-model.drawio), [life cycles](acquirer-spec-life-cycles.drawio) |
| Model diagrams as SVG | [overview](acquirer-spec-model-overview.svg), [merchants](acquirer-spec-model-merchants.svg), [payments](acquirer-spec-model-payments.svg), [money](acquirer-spec-model-money.svg), [disputes](acquirer-spec-model-disputes.svg) |
| Life cycles: states, allowed and forbidden changes | [xlsx](acquirer-spec-life-cycles.xlsx); SVG: [payment](acquirer-spec-cycle-payment.svg), [refund](acquirer-spec-cycle-refund.svg), [dispute](acquirer-spec-cycle-dispute.svg), [payout](acquirer-spec-cycle-payout.svg), [merchant](acquirer-spec-cycle-merchant.svg), [terminal](acquirer-spec-cycle-terminal.svg) |
| Interfaces, event catalogue, load | [xlsx](acquirer-spec-interfaces.xlsx) |
| API for disputes, payouts, statements and webhooks | [OpenAPI 3.1](acquirer-spec-disputes-payouts-openapi.yaml) |
| Events | [30 examples](acquirer-spec-events.json), [JSON Schema](acquirer-spec-events.schema.json) |
| Non-functional requirements | [docx](acquirer-spec-non-functional-requirements.docx) |
| Decision log | [docx](acquirer-spec-decision-log.docx) |

## Try the data model

With the SQLite command line tool, in this folder:

    sqlite3 tidewell.db ".read acquirer-spec-data-model.sql" ".read acquirer-spec-sample-data.sql" "SELECT * FROM v_trial_balance;"

The sample has 18 payments of five merchants, 67 journals and 237 ledger entries. The balance over all accounts is zero.

Payments and refunds have an API description of their own in [`api/`](../api/). The [page of the specification](https://elikalinn.com/resources/acquirer-system-specification/) follows one payout through all the documents.
