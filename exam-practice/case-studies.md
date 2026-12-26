# Case studies

The texts for 45 of the questions. In the CSV file the column `case_study` holds the title. Organisations, people and figures are invented.

## Tap Program: choosing the design option

Questions Q68.1 to Q68.5.

Altair Bank is the third-largest card acquirer in the Republic of Asteria, whose currency is the thaler. Its unit Altair Merchant Services serves 9,600 merchants with 18,400 payment terminals and processes 240 million transactions a year. All authorizations pass through Orion, an acquiring host the bank built itself. The bank is losing merchants: attrition has grown to 9.4% of turnover a year, and market share has fallen from 14.1% to 12.3%. Technical declines reach 2.6% of attempts, and the bank loses 31% of its 96,000 disputes a year because it misses the response deadline. Of the bank's terminals, 7,000 cannot read contactless cards, yet the national card scheme, Vega, requires every terminal to accept them from the start of month 19, with a fine of 5 thalers per terminal per month.

The Tap Program started in month 1. Its sponsor, Helen Ortiz, Head of Merchant Services, decides on scope, budget and timing; the governance approach gives her the final choice of the solution. Margaret Collins is the lead business analyst, and Tom Archer is a business analyst. Ian Bell manages the program. Olivia Nash leads dispute operations, and David Shepherd is the solution architect. The bank's management is risk-averse.

It is now the end of month 3. Eight measurable objectives have been approved, and the business requirements have been validated and prioritized. At full effect, the future state is expected to bring 4.98 million thalers a year. The largest benefit line, a market share gain to 14.0% by the end of year three, carries 46.6% of that value and rests on an assumption. Doing nothing costs the bank about 3.8 million thalers a year, plus up to 0.42 million a year in scheme fines from month 19.

Three design options have been described to the same level of detail. Figures are in millions of thalers; the discount rate is 12%, the horizon five years.

|  | Build: new in-house host | Outsource: Procyon Processing | Hybrid: purchased switch, in-house back office |
|---|---|---|---|
| Investment | 10.4 | 4.6 | 7.8 |
| Extra cost per year | 1.10 | 1.28, rising to 1.68 | 0.60 |
| Time to deliver | 24 months | 12 months | 16 months |
| NPV | −2.79 | 3.10 | 3.69 |
| IRR | 3.5% | 34.4% | 26.2% |
| Payback period | 4.6 years | 2.36 years | 2.92 years |
| ROI over five years | 14.8% | 137.2% | 117.0% |

Under outsourcing, disputes and settlement stay with Procyon, so the bank expects only 80% of the full benefits. Procyon has answered the bank's request for information, but one question is still open: whether the bank would receive the full transaction history if it ever left the contract. The bank can fund the hybrid investment.

Margaret has run a decision analysis of the two strongest options. Ortiz, Nash and Shepherd set the weights of five criteria — NPV, payback period, investment, bank control of the settlement and dispute objectives, and dependence on a vendor — and Ortiz approved the weights before any option was scored. Tom's scores give outsourcing 340 points and the hybrid 435. With weights that favour a fast return on investment, outsourcing would lead, 425 to 390.

Every option replaces the 7,000 terminals through Rigel Tech, which can install at most 700 terminals a month. A pilot in 40 coffee shops runs in months 4–9; mass replacement can start only after it, in month 10.

Margaret must send Helen Ortiz a one-page recommendation this week.

## Tap Program: six months after the roll-out

Questions Q68.6 to Q68.10.

Altair Bank's Tap Program has replaced the bank's card acceptance platform. A purchased front-end switch handles authorizations and reversals; the bank's own back office handles disputes and reconciliation. By the scheme deadline at the start of month 19, Rigel Tech had installed 6,300 new contactless terminals. Stage 3, which delivered the dispute management system, ended in month 20. The old Orion host processes no transactions but still holds the history of past ones. Stage 4, evaluation, runs in months 21–24; the objectives fall due at the end of month 24.

Helen Ortiz, Head of Merchant Services, is the sponsor and decides on all recommendations. A change committee that she chairs meets every two weeks; its members are Ian Bell, the program manager, David Shepherd, the solution architect, and Vera Kim, the QA and certification lead. Margaret Collins, the lead business analyst, attends without a vote. Only changes required by the card scheme or the regulator may use a fast track of three working days. Tom Archer, a business analyst, updates the results table every month.

| Measure | Year 0 | Target | Actual, months 19–24 |
|---|---|---|---|
| Technical declines, share of attempts | 2.6% | ≤ 0.8% | 1.1% |
| Transaction time, 95th percentile | 6.8 s | ≤ 2.0 s | 2.3 s |
| Terminals with contactless reading | 62.0% | 100% | 96.2% (17,700 of 18,400), measured at the start of month 19 |
| Duplicate holds, share of transactions | 0.06% | ≤ 0.01% | 0.03% |
| Disputes lost on deadline | 31% | ≤ 5% | 9%, measured from month 21 |
| Merchant attrition, annualized | 9.4% | ≤ 6.0% | 7.2% |
| Merchants settled on T+1 | none (T+2) | 100% | 100% |

The business case expected 4.98 million thalers a year at full effect. Its largest line, a market share gain, can be measured only at the end of year three; attrition is its leading indicator.

In month 20, the helpdesk reported that cashiers at Basket Market, a supermarket chain, phone the bank to make refunds. Refunds work on the new terminals, but the cashiers were never trained, and the training had no owner.

In month 21, the first monthly figures showed duplicate holds at three times the target, clustered in the minutes when the national switch, NPS, was unavailable for more than a minute. Later that month, Tom and Shepherd traced the stuck reversals in the switch log: the switch stops resending a reversal to NPS after 60 seconds, a factory setting that nobody had compared with the approved requirement to resend until NPS confirms. Such outages account for 48,000 of the 72,000 duplicate holds a year.

The dispute system counts the scheme's 30-calendar-day deadline correctly and sends reminders. Olivia Nash's dispute team works Monday to Friday. The system reports the average response time in working days.

Keeping Orion running costs 1.6 million thalers a year; moving its archive to the back office would cost 0.4 million once.

Ortiz has asked for a summary of what the program delivers against the value expected in the business case.

## Valdora Mutual: index-based crop insurance

Questions Q68.11 to Q68.15.

Valdora Mutual is a regional insurer that covers about 40,000 small farms against drought. It sells policies through 60 farmer cooperatives, whose leaders earn a commission on every policy sold and renewed. Today, each drought claim is settled by a loss adjuster who visits the farm and estimates the damage. In the last drought year, the insurer received 9,000 claims, and payment took 74 days on average. A survey by the cooperatives found that many farmers had sold livestock or borrowed at high interest before the money arrived.

The board has approved an initiative to launch an index-based, or parametric, product before the next planting season, nine months away. The new policy does not measure each farm's loss. It pays a fixed amount per hectare when the index falls below the trigger, and the money goes automatically to the farmer's mobile wallet. Three terms matter: - index — total rainfall measured at the reference weather station during a defined window of the season; - trigger — the index value below which payment starts; - basis risk — the chance that a farm suffers a loss while the index does not trigger, or the reverse.

Rainfall data come from the national weather service under contract. A reinsurer carries 70% of the portfolio risk; the treaty lets it accept or reject the source of index data. The insurance regulator must approve the policy wording before sale, which usually takes about three months.

The sponsor is Helen Varga, Chief Underwriting Officer. Under the governance approach agreed in month 1, she approves the product requirements after a review by the product actuary, Owen Pike, and the head of claims, Tomas Lind. Daniel Mertens is the lead business analyst; he has never worked in crop insurance. Sofia Brandt, the head of sales, manages the relationship with the cooperatives. Marc Duval is the IT manager.

Month 1. The board has approved the business need. Varga will propose measurable objectives, such as the share of eligible farmers paid within a set number of days, to the board at the end of month 2. The stakeholder engagement approach has been agreed. Brandt suggests that, as for the current product, the cooperative leaders speak for farmers in all elicitation.

Month 2. In interviews, cooperative leaders say that crops fail mainly when rain is short in the first six weeks after planting. Pike's draft product uses one window covering the whole 20-week season. The insurer holds 30 years of rainfall records by station and 12 years of yield records by district.

Month 3. Eighteen of the 60 cooperatives lie more than 25 km from the nearest weather station, and Pike expects basis risk to be highest there. Brandt says the policy wording explains basis risk in plain language and the regulator accepts such wording, so no further work is needed.

Month 4. The team has specified about 140 requirements. About half have passed a quality review; none has been approved. Varga asks which requirements must be ready for launch and which can follow in a later release. Duval says that requirements can be ranked only after the sponsor has approved them.

## Northfield Power: notices of planned outages

Questions Q73.16 to Q73.20.

Northfield Power distributes electricity to 1.1 million homes and businesses in a largely rural region. When it plans maintenance that cuts supply, the energy regulator requires it to notify every affected customer at least five working days in advance. Last year Northfield planned 4,200 outages, received 2,400 complaints from customers who said they had not been warned, and paid a regulatory fine of 0.9 million dollars for 30,000 missed notices.

Notices are sent by NotifyPlus, a product the company bought three years ago. It sends a text message, or a letter if the customer has no mobile number, using the contact data held in the billing system. NotifyPlus was accepted after tests showed that every notice it generated was sent.

In month 1, the board launched the Outage Communications program. Its sponsor is Ruth Okafor, Director of Customer Operations, who decides on scope, budget and the choice of solution. Sam Patel is the lead business analyst; Lena Ortega is a business analyst who has joined from a software company. Victor Hale manages field operations, and Grace Lim is the marketing director.

The program has two parts. The first fixes the notices of planned outages; its rules come from the regulator and are audited every year. The second is a mobile app that shows a live outage map and restoration times. Lim wants to release the app in small steps and change it every month based on customer feedback. Lena proposes that the whole program work in two-week sprints with user stories, "as at my previous company".

Month 1. Okafor states the goal of the program: "No customer should ever be surprised by a planned outage." The business requirements have been agreed with her. A description of the current notice process is still being written, and Okafor would prefer to wait for it before anything about the future state is drafted.

Month 2. Sam's team analyzes last year's missed notices. Hale says the cause is obvious: customers do not update their phone numbers. The NotifyPlus logs show something else: 41% of missed notices went to rented premises, where the billing system holds the landlord's number rather than the occupant's. Another 37% concerned large outages: NotifyPlus sends at most 5,000 messages an hour, and on busy days some notices left its queue after the five-day deadline. In the same month, Lena drafts a requirement: "The system shall notify affected customers in good time before planned outages."

Month 3. Two design options for the notices have been described. Upgrade: add occupant contacts and a faster message gateway to NotifyPlus, for 0.6 million dollars once and 0.1 million a year. Replace: a new multi-channel platform, for 2.0 million once and 0.2 million a year; Lim says it could later feed the app. Both options are expected to end the fines and most complaints about notices. The app's requirements have not been elicited yet, and its benefits have not been estimated.

## Harbourside Health: remote monitoring after discharge

Questions Q73.36 to Q73.40.

Harbourside Health runs three hospitals. Patients with heart failure are often readmitted soon after discharge: within 30 days, 24% of them come back, against a national average of 20%. A year ago, the cardiology department started a remote-monitoring service. Three hundred discharged patients received a tablet, a weighing scale and a blood-pressure cuff; their daily readings go to a team of six nurses, who phone a patient whenever a reading crosses a fixed threshold.

The year-one evaluation is complete. Among monitored patients, 30-day readmissions fell to 19%, against a target of 15%. The evaluation found that the service works as designed but has two problems. First, nurses receive about 1,100 alerts a month, and 45% of them are false: the weight threshold is the same for every patient and ignores each patient's normal range. Second, the nurse team works from 8:00 to 18:00, so the 30% of alerts that arrive in the evening are not seen until the next morning; nobody is responsible for evening cover.

The sponsor is Dr Amira Haddad, Chief Medical Officer, who decides on scope and funding. Jonas Weber is the lead business analyst. Clara Mendes is the Director of Nursing, Dr Paul Grant is the head of cardiology, Dr Rita Shaw is the clinical safety officer, and Ivo Novak is the IT manager. Under the governance approach, any requirement that changes a clinical alert rule is approved by the clinical safety officer and the Director of Nursing.

Month 1. Haddad asks Jonas for recommendations on the current service before it grows. The board has also asked for the service to be extended next year to patients with chronic lung disease (COPD) in all three hospitals; the business requirements for the extension have been agreed. Grant proposes to reuse the heart-failure future state for COPD "word for word, targets included, since the pilot has proved it".

Month 2. Jonas's team interviews the nurses, who say that "patients stop taking readings after two weeks". Device data show that 85% of patients sent daily readings in their first eight weeks and 60% after that. Novak suggests specifying an automatic reminder for patients at once.

Month 3. Grant asks to add an ECG patch for every COPD patient, at 400 dollars per patient a year. The requirement has been specified and modelled. Mendes asks how the patch would reduce readmissions for lung disease. Grant says the requirement should be validated only after Dr Shaw has approved it.

Month 4. New requirements for personal alert thresholds, based on each patient's normal range, have passed verification. Grant, as the most senior clinician, asks Jonas to record his signature as the approval, so that development can start next week.

## City of Brennmoor: online food-business licences

Questions Q73.56 to Q73.60.

Brennmoor is a city of 600,000 people. Its licensing office decides about 6,000 applications a year for food-business licences — restaurants, cafés and food trucks. Applicants fill in a twelve-page paper form, which 40 licensing officers check. The city statute requires a decision within 60 working days; last year the average was 74 working days, and 31% of applications were returned at least once as incomplete. The statute also obliges the city to accept a paper application from anyone who asks for one, and it reserves all changes to licence fees for the city council.

In month 1, the council approved a program to move licence applications online. Its objectives are an average decision time of 30 working days and no more than 10% of applications returned as incomplete by the end of year two. The sponsor is Hanna Kowal, Head of Licensing, who decides on scope and budget. Ana Ruiz is the lead business analyst, and Mark Chen is a business analyst. Leo Brandt is the city's IT director, and Ingrid Sato is the city lawyer.

This is the office's second online service. Last year, its analysts specified an online street-trading permit. In testing, 40% of that service's requirements had to be changed; most changes concerned hygiene-inspection rules that nobody had checked with the environmental health officer. Brandt blames "weak analysts". Kowal asks Ana to make sure this does not happen again before the licence requirements are written.

Month 1. Kowal tells Ana that the future state is simple: "All applications online. Paper goes." Sato reminds them of the statute.

Month 2. Kowal proposes that her deputy decide on every requirement and every change in the program, "so that we move fast", including a fee for fast-track applications that she wants to introduce.

Month 3. Mark has specified the online application. He copied the paper form field by field — 186 fields — "because the officers know this form". The officers say that they use about a third of the fields for most decisions, and that several fields duplicate data the city already holds in its business register.

Month 4. The requirements are validated and prioritized, and the change strategy is approved. Brandt wants his team to build the system. The regional association of municipalities offers a licensing product that twelve other cities use, and the city's own GIS already holds the zoning maps and the areas where food trucks may trade. Brandt and the procurement office each ask Ana to recommend their preferred way to Kowal this week.

## Frostway Logistics: temperature records for chilled deliveries

Questions Q73.76 to Q73.80.

Frostway Logistics delivers chilled and frozen food from 12 depots to 2,400 supermarkets. It runs 900 refrigerated trucks, and about 30% of its deliveries are made by subcontracted carriers in their own trucks. When a supermarket finds goods too warm on arrival, it rejects them and claims their value from Frostway; claims cost Frostway 6.2 million dollars last year. Today, drivers record temperatures by hand at loading and at delivery, and the food safety authority requires these records to be kept for two years.

The board has approved a program to fit wireless temperature sensors in every trailer and to replace paper records with electronic delivery records. Its objective is to cut the value of temperature claims by 30% within 18 months. The sponsor is Rachel Ng, Chief Operating Officer, who decides on scope and budget. Daniel Osei is the lead business analyst. Petra Holm heads quality and food safety, and Marco Silva is the commercial director.

A pilot has run for three months in the northern region with 80 trucks. Frostway's own records show that rejected deliveries there fell by 25%. Two large supermarket chains report no change: they count rejected pallets rather than rejected deliveries, and they take their figures from their own receiving systems.

Requirements for the national roll-out come from four groups. Supermarkets want electronic delivery records with the temperature history at the dock. Holm's team wants alarms when a trailer warms up, records kept for the authority and an audit trail. Drivers want fewer manual steps. IT wants the sensors to work with the existing route-planning system. About 140 requirements exist: some were approved for the pilot, others are drafts. Nobody has yet described what should happen when a sensor stops sending data during a trip.

One draft requirement, written at Silva's request and already specified and modelled, says that the driver receives a phone alert every minute while the temperature is outside its limits. Drivers are not allowed to use their phones while driving, and most trips last under two hours.

For the first national release, the budget covers about half of the requirements. Silva wants the supermarket-facing features first, because the largest chain is threatening to move its business. Holm wants the alarms first. The subcontracted carriers have not been told about the program. Silva thinks they should be left out "because they are not our trucks", although their deliveries account for 40% of the claims.

## Tap Program: months 10–12

Questions Q73.96 to Q73.100.

Altair Bank is a card acquirer in the Republic of Asteria, whose currency is the thaler. Its Tap Program is changing the way the bank accepts card payments. The pilot stage, months 4–9, put a new switch and 300 terminals into 40 coffee shops of Grain Coffee. Stage 2, months 10–19, replaces 7,000 terminals that cannot read contactless cards: the national card scheme, Vega, requires every terminal to accept them from the start of month 19. Stage 3, months 14–20, builds the bank's own back office: a dispute management system, reconciliation, and refunds without a call to the bank. Requirements for the messages between terminals, the switch and the scheme must pass Vega certification.

Helen Ortiz, Head of Merchant Services, is the sponsor. She chairs the change committee, which meets every two weeks; its members are Ian Bell, the program manager, David Shepherd, the solution architect, and Vera Kim, QA and certification lead. Kim notes on every request whether it would need Vega certification again. Margaret Collins, the lead business analyst, prepares impact analyses and keeps the minutes but does not vote; Tom Archer is a business analyst. A fast track, with the impact analyzed in three working days, exists only for mandatory scheme and regulatory requirements. The program's decision criteria for priorities are compliance with scheme and regulatory rules first, then contribution to the objectives O1–O8, then dependencies and cost.

In month 10, Vega returned 27 of 150 message requirements with comments: 18% against a target of no more than 5%. Of the 20 reversal requirements that Tom had reviewed with Shepherd before submission, only one came back; of the 130 others, 26 did. In 24 of the 27 comments, a field was described differently from Vega's rules: the descriptions had been copied from the documentation of Orion, the bank's old host, which uses a 1987 dialect of ISO 8583. Margaret has made a review by Shepherd, with a checklist, mandatory for every requirement that goes to Vega certification. The next submission covers the stage 2 terminals.

Arthur Lewis, owner of Grain Coffee, wants tips in the first terminal release: the barista offers the customer a tip on the screen before the tap, and the tip goes in the same authorization. He calls it "a matter of survival" for his coffee shops. Whether the tip is a percentage or an amount is not yet settled.

In month 11, Tom combined all requirements into four viewpoints: merchant, cardholder, bank operations and compliance. No viewpoint describes the refund of a purchase after the merchant's shift has closed and the purchase has gone into the clearing file. A workshop on refunds is planned for month 12 with the IT director of Basket Market, a merchant accountant and Shepherd.

Stage 3 also needs dispute experts. The capability "manage disputes" is used by Olivia Nash's dispute team, by Ryan Garrett's merchant helpdesk, which takes the complaints that grow into disputes, and by Paul Young's fraud team, which handles fraud disputes. The experts can give the program half a day a week.

## Harlow Machinery: dealer warranty claims, release 2

Questions Q73.116 to Q73.120.

Harlow Machinery builds tractors and combine harvesters and sells them through 180 independent dealers in four countries. When a machine fails under warranty, the dealer repairs it and claims the parts and labour from Harlow. Until last year, claims arrived by e-mail with scanned forms; Harlow paid dealers on average 46 days after the repair and rejected 12% of claims for missing data. About 30% of warranty costs are caused by parts bought from component suppliers, yet Harlow recovers only 8% of those costs from the suppliers.

The program's objectives are to pay dealers within 15 days on average, to cut rejected claims to 4% and to recover 25% of supplier-caused costs, all within 18 months. Helen Brooks, Vice-President After-Sales, is the sponsor and decides on scope and budget; she chairs the change board, which meets once a month. Nina Larsen is the lead business analyst. Neil Becker is the warranty manager, Luis Moreno the purchasing director and Raj Mehta the head of quality engineering. Fiona Walsh chairs the dealer council, which speaks for the dealers.

Release 1, a claims portal for dealers with mandatory fields, photo upload and automatic checks, went live five months ago. The performance analysis shows that rejected claims have fallen to 5% and that Becker's team approves a claim within three days on average. Payment still takes 21 days: approved claims wait for finance's payment run, which takes place twice a month. Some dealers attach photos too dark to show the failed part.

Release 2 is being designed. It covers supplier recovery: sending evidence of failed parts to the suppliers and claiming the costs back. Its requirements have been validated and prioritized, and Brooks has approved them as the release 2 baseline. Three approaches are on the table: build recovery into Harlow's own portal; outsource it to a specialist firm that keeps 15% of what it recovers; or a hybrid, in which Harlow's portal collects the evidence and the firm negotiates with the suppliers. Moreno favours the firm. Mehta's quality engineers, who would examine the returned parts, have not been asked about release 2.

Since release 1 went live, dealers have sent 40 small change requests, such as screen wording, field order and help texts, and two large ones, including the dealer council's request to handle goodwill repairs outside warranty in the portal. Becker wants every request to go to the monthly change board, whose backlog is already three months long.

Walsh has asked to see the release 2 design options before the dealer council meets next week. The options are still drafts, and they contain the specialist firm's fee and cost figures for individual suppliers.
