# Dictionary of payment metrics

Twenty metrics of an acquirer and ten of an issuer. For each one: what is counted above the line, what below it, on which date, what is left out, and who answers for it.

| Process | Files |
|---|---|
| payments-metric-dictionary | [.sql](payments-metric-dictionary.sql) · [.xlsx](payments-metric-dictionary.xlsx) |

The SQL uses the SQLite dialect. 26 of the 30 queries run on the practice database in [`sql/`](../sql/); A05, A06, I01 and I10 bring a small sample of their own, because that database has no such data.

The method, and nine ways a metric goes wrong: [Payment metrics and reporting](https://elikalinn.com/guides/payments-metrics-and-reporting/).
