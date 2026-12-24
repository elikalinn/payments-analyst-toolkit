# Labs

Each lab is one working situation, the files an analyst would have on that day, and seven or eight tasks. The faults are planted, so there is a right answer. Everything takes place at two fictional companies, the acquirer Tidewell Payments and the grocery chain Dunebrook Markets.

| Lab | What you work out | Time |
|---|---|---|
| [`iso-8583-trace-why-declined`](iso-8583-trace-why-declined/) | Eight payment traces, 61 messages in readable fields. Find who said no, the real cause behind each response code, and the money left on hold. | 45 to 60 minutes |
| [`three-file-reconciliation`](three-file-reconciliation/) | Match a store's terminal batches to the acquirer's clearing report and the bank statement, find seven planted breaks and build the bridge. | 60 to 90 minutes |
| [`approval-rate-drop`](approval-rate-drop/) | 8,644 payment requests over eight weeks. Separate repeats and channel mix from the real fall, find the cause and count the lost orders. | 60 to 90 minutes |
| [`bin-table-audit`](bin-table-audit/) | An acquirer's 46-row BIN table, the networks' file and a day of transactions. Find ten faults, then count the declines they caused. | 60 to 90 minutes |
| [`jaywan-routing-configuration`](jaywan-routing-configuration/) | A range table, twelve routing rules and 901 payments. Find which Jaywan payments took the wrong network and which setting sent them there. | 60 to 90 minutes |
| [`settlement-net-position`](settlement-net-position/) | Turn one day of 730 clearing records into three net positions and five merchant payouts, then find three errors in a finance draft. | 60 to 90 minutes |
| [`merchant-statement-audit`](merchant-statement-audit/) | A statement that adds up and is still wrong. Rebuild every fee from the contract and 2,491 transactions, and find eight billing errors. | 60 to 90 minutes |
| [`dispute-evidence-decision`](dispute-evidence-decision/) | Six card disputes with evidence packs: work out each deadline, match the evidence to the record, then defend, accept or ask the merchant for more. | 45 to 60 minutes |

**How to work.** Read the lab's `README.md`, use the CSV files or the workbook, and write your answers down. In Excel prefer the workbook: opened directly, a CSV loses leading zeros in codes and reference numbers. The hints stand below the tasks. The worked answers are in [`solutions/`](solutions/), one file per lab. On the lab's web page a form tells you which of your answers are wrong and gives a hint instead of the solution.

**For teams and teachers.** Every lab folder can be handed out without its solution. Copy the folder, keep the credit line of the [licence](../README.md#licence).
