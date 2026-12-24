# Worked answers: read the ISO 8583 trace, find why it was declined

Tasks and data: [`labs/iso-8583-trace-why-declined`](../iso-8583-trace-why-declined/)

## Task 1

The codes are 54, 15, 65 (then 00), 55, 51, 57, 94 and 91; [response codes](https://elikalinn.com/resources/card-response-codes/) gives their names. The host set two of them. In **T2** it answered after 11 milliseconds and no message left for the network. In **T8** the network said nothing for 20 seconds, so the host closed the payment itself. The other six came back from the network side.

## Task 2

**T1: the expiry date is in the wrong order.** DE 14 says 1228 and 0927, which reads as month 28 of 2012 and month 27 of 2009. The same cards at the tills send 2812 and 2709. The new checkout release of 13 December passes the date as typed, MMYY, instead of YYMM.

**T2: the card range is missing.** The card starts with 222300. Mastercard numbers also run from 2221 to 2720, and Tidewell's table holds only 51 to 55. The host found no route and answered 15. Load the range.

## Task 3

**T3 is the issuer's rule, working.** Two taps got 65, then the same card with chip and PIN was approved. Issuers count payments without a PIN and ask for one after a limit. Only the till can improve: on 65 it should ask for the card and PIN at once.

**T4 is Tidewell's fault.** On till 2 both PIN payments failed with 55, for two cards on two networks, while a tap without PIN passed. One card then worked on till 3. Till 2's PIN key was loaded on 13 December at 21:40, the evening before. It does not match the key in the host, so correct PINs decrypt to nonsense. Take till 2 off PIN payments now: repeated 55s can block a customer's PIN.

## Task 4

**T5: DE 4, the amount.** The terminal sent 000000008500; the host sent the network 000000850000, AED 8,500.00, while tag 9F02 still says AED 85.00. Till 4 runs software 5.2.0, which sends fils, but the host's profile reads its amounts as whole dirhams and multiplies by 100. The 51 is honest: the customer did not have AED 8,500. A richer customer would have been approved, and charged, a hundred times too much. Stop the till first, then look for its approved sales.

**T6: DE 18, the category.** Till 5 is set up as 5921, package stores selling alcohol; the other tills are 5411, grocery. Some issuers block 5921. Correct the profile, and check the interchange and reports of everything till 5 has sold.

## Task 5

After three seconds without an answer the host sent **the same request again as a new 0100** on link B: same STAN, DE 7 and RRN. A repeat should say so, as 0101. The network had already received the first copy, so it answered 94, duplicate.

Then the host **passed 94 to the till as a decline**. It means "I have this one already", and the first copy may well be approved; the hold in the customer's app says it was. The trace has no 0400. On 94 the host must find the original's result or reverse it. Until it does, AED 312.00 stays on hold.

## Task 6

The network's approval arrived 21.7 seconds after the request, 1.7 seconds after the timeout. Reversing was right. But DE 90 was built from the reversal's own STAN and time:

|  | MTI | STAN | DE 7 | Acquirer | Forwarding |
|---|---|---|---|---|---|
| Sent | 0100 | 004570 | 1214143025 | 00000999101 | 00000000000 |
| Correct | 0100 | **004564** | **1214143005** | 00000999101 | 00000000000 |

The issuer found no such original and answered 25, unable to locate record. The late approval 847154 therefore still holds AED 268.75. Correct value: `010000456412141430050000099910100000000000`. Send a corrected reversal, and put an alarm on every 0410 with 25. With T7, **AED 580.75** of customers' money is on hold for sales that never happened.

## Task 7

By code, **eight** of the eleven look like the issuer's decision: 54 twice, 65 twice, 55 twice, 51 and 57. In truth an issuer decided on correct data only **twice**, both taps of T3.

| Trace | Code | Real cause | Who fixes it |
|---|---|---|---|
| T1 | 54 | Expiry sent as MMYY | Web shop's gateway |
| T2 | 15 | Range missing | Tidewell, reference data |
| T3 | 65 | Issuer's count of PIN-free taps | Nobody; improve the prompt |
| T4 | 55 | PIN key on till 2 | Tidewell, key management |
| T5 | 51 | Amount multiplied by 100 | Tidewell, terminal profile |
| T6 | 57 | Wrong MCC on till 5 | Tidewell, merchant set-up |
| T7 | 94 | Repeat sent as a new request | Tidewell, host |
| T8 | 91 | Late answer, wrong DE 90 | Tidewell, host |

## What this looks like at work

Support asks the customer; an analyst compares. The same card on another till, the same till with another card, the same field on the next leg: three comparisons solve most declines without calling the issuer. Then ask who else is affected, because a set-up fault never hits one customer. Four of these causes began with a change: a release, a key load, a software version, a new till. Keep the change log beside the trace.
