# Worked answers: find the misrouted payments on co-badged Jaywan cards

Tasks and data: [`labs/jaywan-routing-configuration`](../jaywan-routing-configuration/)

## Task 1

473 purchases qualify: 224 on mono-badged and 249 on co-badged cards. **403 went through UAESWITCH: 85.2%** (stores 86.4%, web 79.5%). Every mono-badged payment is right, so all the loss is on co-badged cards. A report that counts "Jaywan volume" from the UAESWITCH file would show no problem at all.

## Task 2

**83 purchases.** Seventy, AED 16,249.75, belong on UAESWITCH and went to Visa or Mastercard; 68 of them were approved. Thirteen, AED 2,025.00, are ordinary Mastercard cards sent to UAESWITCH, and all thirteen were declined. Only the thirteen will ever reach the help desk.

## Task 3

| Where | Fault | Purchases | AED |
|---|---|---|---|
| Host, C07 | 42424230–39 is loaded as plain Visa; the co-badge flag is lost | 24 | 3,469.75 |
| Gateway | 52008260–69, valid from 1 December, is missing: the copy dates from 12 November | 17 | 3,462.50 |
| Host, C12 | 55555540–59 is twice as wide as the scheme's 55555540–49 | 13 | 2,025.00 |

Each range is right in the other copy. A file comparison between host and gateway would have caught all three.

## Task 4

- **RR-01**, 21 purchases, AED 2,529.50: all co-badged cards at fuel stations (MCC 5541) go to the partner. A commercial agreement was written as a routing rule and placed above the domestic one.
- **RR-02**, 8 purchases, AED 6,788.00: a hotel in the UAE prices in US dollars, and the rule treats foreign currency as cross-border. The test for domestic is the merchant's country.

Delete both. Payments abroad do not need RR-02: RR-04 and RR-05 already cover them.

## Task 5

**11 refunds**, AED 1,689.25, through **RR-06**, which sends every co-badged refund to the partner. Do not count 15: four of the refunds on the partner network belong to purchases that had gone there by mistake, so they followed their purchase. The right rule is "the original's network", looked up from the purchase.

## Task 6

**T04.** The inventory says AID and kernel are loaded, yet all 32 of its co-badged payments used the partner application, inserted as well as tapped. T06 has no AID, and T08 has no kernel, so its taps choose the partner and its inserts choose Jaywan: both behave as recorded.

Where the range and the rules were right, the host still sent these payments to UAESWITCH: 42 of the 68. They are not misrouted; they are the list of terminals to update. T04 also shows no mono-badged payment all week, because a terminal without the AID refuses such a card before anything reaches the host.

## Task 7

| Step | Share through UAESWITCH | Wrong payments, refunds included |
|---|---|---|
| As found | 85.2% | 94 |
| Three table faults fixed | 93.9% | 42 |
| RR-01 and RR-02 deleted | 100.0% | 15 |
| RR-06 changed to the original's network | 100.0% | 0 |

After the third step the share is perfect and 15 refunds would still go astray: the headline metric does not see them.

**For AEP:** the network for the 12 Muscat payments (AED 1,909.75); whether the 31 partner-scheme wallet tokens should be mapped to a co-badged card; whether chip data from the partner application is accepted through UAESWITCH.

## What this looks like at work

Nobody will hand you the requirement table: you write it, and the status column is the part reviewers thank you for. It stops a team from "fixing" the Muscat payments on a guess. The daily control is short: domestic payments on Jaywan ranges that did not go to UAESWITCH, by rule, table copy and terminal, plus refunds whose network differs from the purchase.

## Sources

- Al Etihad Payments. UAE residents can now use Jaywan to pay in 200 foreign countries with co-badge card. 10 March 2025. https://aep.ae/en/news-media/press-releasesarticles/uae-residents-can-now-use-jaywan-to-pay-in-200-foreign-countries-with-co-badge-card/
- Al Etihad Payments. Al Etihad Payments Signs Jaywan Co-Badging Agreements with International Card Schemes. 14 April 2025. https://aep.ae/en/news-media/press-releasesarticles/al-etihad-payments-signs-jaywan-co-badging-agreements-with-international-card-schemes/
