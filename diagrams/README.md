# Process diagrams

Eight card payment processes that analysts redraw on almost every project, and four diagrams from one fictional SoftPOS project. The `.drawio` file is the editable source.

| Diagram | Files | Guide |
|---|---|---|
| Card authorisation, four-party model | [draw.io](01-authorisation-four-party.drawio) · [SVG](01-authorisation-four-party.svg) · [PNG](01-authorisation-four-party.png) | [The authorisation route, end to end](https://elikalinn.com/guides/authorisation-route/) |
| Clearing and settlement, day 0 to day N | [draw.io](02-clearing-settlement-timeline.drawio) · [SVG](02-clearing-settlement-timeline.svg) · [PNG](02-clearing-settlement-timeline.png) | [Card payment clearing](https://elikalinn.com/guides/clearing-after-approval/) |
| Reversal, void and refund | [draw.io](03-reversal-void-refund.drawio) · [SVG](03-reversal-void-refund.svg) · [PNG](03-reversal-void-refund.png) | [Reversals, voids and refunds](https://elikalinn.com/guides/reversals-voids-refunds/) |
| Chargeback lifecycle, Visa and Mastercard | [draw.io](04-chargeback-lifecycle.drawio) · [SVG](04-chargeback-lifecycle.svg) · [PNG](04-chargeback-lifecycle.png) | [Disputes and chargebacks in the UAE](https://elikalinn.com/guides/disputes-chargebacks-uae/) |
| Wallet token provisioning and payment | [draw.io](05-wallet-token-provisioning-payment.drawio) · [SVG](05-wallet-token-provisioning-payment.svg) · [PNG](05-wallet-token-provisioning-payment.png) | [Tokenisation and digital wallets](https://elikalinn.com/guides/tokenisation-and-wallets/) |
| E-commerce payment with 3-D Secure | [draw.io](06-ecommerce-3-d-secure.drawio) · [SVG](06-ecommerce-3-d-secure.svg) · [PNG](06-ecommerce-3-d-secure.png) | [E-commerce acquiring and 3-D Secure](https://elikalinn.com/guides/ecommerce-acquiring-3d-secure/) |
| Aani QR payment at a merchant | [draw.io](07-aani-qr-merchant.drawio) · [SVG](07-aani-qr-merchant.svg) · [PNG](07-aani-qr-merchant.png) | [Aani for merchants](https://elikalinn.com/guides/aani-for-merchants/) |
| Co-badged card, the routing decision | [draw.io](08-co-badged-routing-decision.drawio) · [SVG](08-co-badged-routing-decision.svg) · [PNG](08-co-badged-routing-decision.png) | [Co-badged Jaywan cards](https://elikalinn.com/guides/co-badged-cards-routing/) |

## How to use and edit them

**Formats.** The `.drawio` file is the editable source. The `.svg` is a vector picture for Word, PowerPoint, Confluence or a wiki page: it stays sharp at any zoom. The `.png` is 2,400 pixels wide, for tools that do not take SVG.

**Editing in diagrams.net.** Use the free desktop app or the web app at diagrams.net: choose File › Open from › Device and pick the `.drawio` file. Double-click any box or arrow to change its text. In the sequence diagrams the participants are lifeline shapes and the messages are free arrows, so to add a step, select the arrows below it, move them down and copy an existing arrow. To restyle everything at once, use Edit › Select Edges or Select Vertices, then the Style panel. Export with File › Export as › SVG or PNG.

**Conventions.** Solid blue arrows are requests, dashed ones responses, green arrows money. Grey boxes on a lifeline are checks that participant runs. Amber boxes mark what is illustrative or not published. Message names are in plain English, with the ISO 8583:1987 message type indicator (MTI) where one is standard, as in the [ISO 8583 message library](https://elikalinn.com/resources/iso-8583-message-library/): 0100/0110 authorisation, 0400/0410 reversal, 0420/0430 reversal advice, 0120/0130 advice. Networks run their own dialects, and the specifications of UAESWITCH and Jaywan are not public.

**Values.** Timers, cut-offs, limits and amounts are illustrative, taken from the worked examples in the guides. Replace them with your scheme's and your own systems' values before sign-off, and keep the "not published" notes until the scheme documents arrive.

## SoftPOS project

Four sequences of the fictional project "Tidewell Tap", in which a phone becomes the card terminal of a small shop. The story behind them is in the [case study](https://elikalinn.com/resources/case-softpos-launch-project/).

| Diagram | Files |
|---|---|
| Onboarding, from the phone check to the first sale | [draw.io](softpos-project/a-onboarding.drawio) · [SVG](softpos-project/a-onboarding.svg) |
| A tap | [draw.io](softpos-project/b-tap.drawio) · [SVG](softpos-project/b-tap.svg) |
| A refund | [draw.io](softpos-project/c-refund.drawio) · [SVG](softpos-project/c-refund.svg) |
| A blocked phone | [draw.io](softpos-project/d-device-blocked.drawio) · [SVG](softpos-project/d-device-blocked.svg) |

## What the diagrams leave out

These diagrams follow messages. For who does what, waits and deadlines, use the [BPMN library of ten card processes](https://elikalinn.com/resources/bpmn-card-process-library/), from onboarding to incident handling.

They show one illustrative setup per process, not every variant: no ATM flows, no single-message (0200) purchases, no Jaywan dispute stages, and only the acquirer-to-network leg in message terms. For field-level detail use the [ISO 8583 message library](https://elikalinn.com/resources/iso-8583-message-library/); for requirement and test templates that match these processes, see [Templates](https://elikalinn.com/resources/templates/); for one-page summaries, [Cheat sheets](https://elikalinn.com/resources/cheat-sheets/).

If you publish a diagram, write "Diagram: elikalinn.com" or "Based on a diagram by elikalinn.com" next to it or in the sources of the document.
