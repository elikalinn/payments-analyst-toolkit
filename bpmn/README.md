# Ten card processes in BPMN 2.0

Process models for people who write requirements for acquirers and issuers. Each `.bpmn` file carries positions and sizes and is valid against the BPMN 2.0 schemas of the Object Management Group. The same model comes for draw.io and as SVG and PNG.

They show what usually gets lost: an answer that never comes, a payout that comes back, a deadline that nobody watches.

| # | Process | Pool that is open | BPMN worth copying | Files |
|---|---|---|---|---|
| 1 | Merchant onboarding | Acquirer | Parallel split and join, timer on a task, timer in the flow | [bpmn](bpmn-01-merchant-onboarding.bpmn) · [drawio](bpmn-01-merchant-onboarding.drawio) · [svg](bpmn-01-merchant-onboarding.svg) · [png](bpmn-01-merchant-onboarding.png) |
| 2 | Terminal activation | Acquirer | Error event on a task, a loop | [bpmn](bpmn-02-terminal-activation.bpmn) · [drawio](bpmn-02-terminal-activation.drawio) · [svg](bpmn-02-terminal-activation.svg) · [png](bpmn-02-terminal-activation.png) |
| 3 | Purchase authorisation with a time-out | Acquirer and issuer | Event-based gateway, compensation, two starts in one pool | [bpmn](bpmn-03-purchase-authorisation-time-out.bpmn) · [drawio](bpmn-03-purchase-authorisation-time-out.drawio) · [svg](bpmn-03-purchase-authorisation-time-out.svg) · [png](bpmn-03-purchase-authorisation-time-out.png) |
| 4 | End of day and clearing | Acquirer and issuer | Cut-off timer, multi-instance sub-process | [bpmn](bpmn-04-end-of-day-and-clearing.bpmn) · [drawio](bpmn-04-end-of-day-and-clearing.drawio) · [svg](bpmn-04-end-of-day-and-clearing.svg) · [png](bpmn-04-end-of-day-and-clearing.png) |
| 5 | Merchant payout | Acquirer | Scheduled start, loop per merchant, second start | [bpmn](bpmn-05-merchant-payout.bpmn) · [drawio](bpmn-05-merchant-payout.drawio) · [svg](bpmn-05-merchant-payout.svg) · [png](bpmn-05-merchant-payout.png) |
| 6 | Refund | Merchant and acquirer | Three pools talking, two message starts | [bpmn](bpmn-06-refund.bpmn) · [drawio](bpmn-06-refund.drawio) · [svg](bpmn-06-refund.svg) · [png](bpmn-06-refund.png) |
| 7 | Chargeback, acquirer side | Acquirer | Deadline as an event sub-process, two event-based gateways | [bpmn](bpmn-07-chargeback-acquirer.bpmn) · [drawio](bpmn-07-chargeback-acquirer.drawio) · [svg](bpmn-07-chargeback-acquirer.svg) · [png](bpmn-07-chargeback-acquirer.png) |
| 8 | Card issuing and activation | Issuer | Parallel paths with separate ends | [bpmn](bpmn-08-card-issuing-and-activation.bpmn) · [drawio](bpmn-08-card-issuing-and-activation.drawio) · [svg](bpmn-08-card-issuing-and-activation.svg) · [png](bpmn-08-card-issuing-and-activation.png) |
| 9 | Lost card and replacement | Issuer | Call activity, non-interrupting timer | [bpmn](bpmn-09-lost-card-and-replacement.bpmn) · [drawio](bpmn-09-lost-card-and-replacement.drawio) · [svg](bpmn-09-lost-card-and-replacement.svg) · [png](bpmn-09-lost-card-and-replacement.png) |
| 10 | Incident handling | Acquirer | Conditional start, three parallel tracks | [bpmn](bpmn-10-incident-handling.bpmn) · [drawio](bpmn-10-incident-handling.drawio) · [svg](bpmn-10-incident-handling.svg) · [png](bpmn-10-incident-handling.png) |

## Practice: find six mistakes

A hotel takes a hold at check-in and clears the final bill at check-out. The first model contains six modelling mistakes, the second one is correct. The task and the explanation of each mistake are on the [page of the library](https://elikalinn.com/resources/bpmn-card-process-library/#practice-find-six-mistakes).

- Model with six mistakes: [bpmn](bpmn-practice-hotel-with-six-mistakes.bpmn) · [svg](bpmn-practice-hotel-with-six-mistakes.svg) · [png](bpmn-practice-hotel-with-six-mistakes.png)
- Corrected model: [bpmn](bpmn-practice-hotel-solution.bpmn) · [drawio](bpmn-practice-hotel-solution.drawio) · [svg](bpmn-practice-hotel-solution.svg) · [png](bpmn-practice-hotel-solution.png)

## Before you use a model

- Every time limit is illustrative unless the page of the library names its rule. Replace the values before sign-off.
- Tidewell Payments, Saltmere Bank and Dunebrook Markets are fictional.
- The files open without a warning in bpmn-js 18.33, the library Camunda Modeler is built on. Camunda Modeler and Bizagi Modeler themselves were not tested.
- The models are documentation. They are not set up to run in a process engine.
- Jaywan's message formats, time limits and dispute stages are not public and do not appear.

What each process is for: [BPMN library](https://elikalinn.com/resources/bpmn-card-process-library/). The symbols and five expensive modelling mistakes: [BPMN for card processes](https://elikalinn.com/guides/bpmn-for-card-processes/).
