# Worked answers: settlement net position — from gross sales to net cash

Tasks and data: [`labs/settlement-net-position`](../settlement-net-position/)

## Task 1

| AED | Visa | Mastercard | Jaywan | Total |
|---|---|---|---|---|
| Purchases (711) | 302,919.65 | 152,651.85 | 96,807.15 | 552,378.65 |
| Refunds (14) | −36,892.50 | −16,256.15 | −1,052.05 | −54,200.70 |
| Chargebacks (4) | −2,534.25 | −2,835.00 | 0.00 | −5,369.25 |
| Second presentments (1) | 0.00 | +3,240.00 | 0.00 | +3,240.00 |

## Task 2

Interchange on purchases is **AED 5,212.58**, and the cap reduces **37** purchases: 20 on Visa, 7 on Mastercard, 10 on Jaywan. All 37 are above AED 5,000, the point where both caps of the general segment begin to bite: 0.75% of 5,000 is 37.50 and 1.00% is 50.00. Without caps the bill would be AED 586.29 higher.

## Task 3

| AED | Visa | Mastercard | Jaywan | Total |
|---|---|---|---|---|
| Net of task 1 | 263,492.90 | 136,800.70 | 95,755.10 | 496,048.70 |
| Interchange on purchases | −2,918.72 | −1,519.22 | −774.64 | −5,212.58 |
| Interchange on refunds | +491.73 | +222.61 | +10.09 | +724.43 |
| Scheme fee | −302.92 | −152.65 | −96.81 | −552.38 |
| **Net position** | **260,762.99** | **135,351.44** | **94,893.74** | **491,008.17** |

All three equal the networks' advice. Tidewell receives on every network, because it only acquires; a bank that also issues cards would net the two halves.

## Task 4

| Network | Wrong line | Draft | Correct | Draft net is |
|---|---|---|---|---|
| Visa | Interchange on purchases | −3,215.36 | −2,918.72 | 296.64 too low: the caps were left out |
| Mastercard | Chargebacks | +2,835.00 | −2,835.00 | 5,670.00 too high: the sign is wrong, so the error is double |
| Jaywan | Interchange on refunds | −10.09 | +10.09 | 20.18 too low: charged instead of returned |

In total the draft is AED 5,353.18 too high. Checked only in total, the two smaller errors would have looked like part of the large one.

## Task 5

| AED | Dunebrook Markets | Travel agency |
|---|---|---|
| Purchases | 50,426.15 | 237,265.00 |
| Refunds and chargebacks | −574.95 | −9,700.00 |
| MDR (1.10%; 2.30%) | −554.69 | −5,457.10 |
| VAT, 5% of the MDR | −27.73 | −272.86 |
| **Before reserve** | **49,268.78** | **221,835.04** |
| Held today, 10% | — | −22,183.50 |
| Released: held on 16 September | — | +12,447.64 |
| **Payout** | **49,268.78** | **212,099.18** |

16 September plus 90 days is 15 December. After today Tidewell holds AED 809,165.78 of the agency's money: 799,429.92 − 12,447.64 + 22,183.50. It is a liability to the merchant, not income.

## Task 6

Purchases of 24,751.00 less refunds of 43,175.00, MDR of 470.27 and VAT of 23.51 give **−AED 18,917.78**. The hotel receives nothing and the deficit moves to Wednesday. The networks still deduct the refunds today, so Tidewell lends the hotel the money, unsecured, until its next sales cover it. A second day like this is a credit-risk question.

## Task 7

| AED |  |
|---|---|
| Received from the networks, 15:00 | 491,008.17 |
| Paid to merchants, 10:00 | −494,674.06 |
| **Cash for the day** | **−3,665.89** |
| MDR 10,053.87 less net interchange 4,488.15 and scheme fees 552.38 | **+5,013.34** |
| VAT collected, owed to the tax authority | +502.69 |
| Reserve held less released | +9,735.86 |
| Hotel deficit funded | −18,917.78 |

Tidewell paid out AED 3,665.89 more than it received on a day when it earned **AED 5,013.34**. Between 10:00 and 15:00 it funded the whole AED 494,674.06. Payouts come to 49,268.78 + 200,190.13 (furniture) + 212,099.18 + 33,115.97 (petrol).

## What this looks like at work

Real positions carry more lines, such as fee collections, currency conversion and adjustments, but the discipline is the same. Compare by network and line, never in total. Write the sign of every line into the specification. Keep reserve, VAT and margin in separate accounts, because the bank balance mixes them. And send treasury the funding figure for 10:00, not only the net for 15:00. The mechanics are in the guide to [settlement and net positions](https://elikalinn.com/guides/settlement-net-positions/).
