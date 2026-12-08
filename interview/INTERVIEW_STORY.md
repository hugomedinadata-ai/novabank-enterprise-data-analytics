# NovaBank — Interview Story

## Situation
A banking analytics process needs more than a dashboard: source data must be traceable, exceptions must be managed, and financial outputs must reconcile.

## Task
Build a synthetic end-to-end case study demonstrating controlled ingestion, data quality, target loading, audit/reconciliation, and executive analytics.

## Actions
- Structured a layered pipeline across staging, quality controls, quarantine/review, target, audit, and BI.
- Defined batch-level count and amount controls.
- Integrated a 1,584-row financial dataset into SQL Server.
- Detected a decimal precision mismatch between the imported source and the target, preserved a pre-correction backup, aligned the target to DECIMAL(18,6), and reran row-level reconciliation.
- Created Power BI measures for portfolio, overdue exposure, provisions, IMOR, revenue, costs, net result, and margin.

## Results
- Transaction example: 13 records received, 11 processed, 2 quarantined, zero amount difference.
- Financial reconciliation: 1,584 source and target rows, zero duplicate keys in the checked datasets, zero row-level differences.
- Norte 2026 financial totals reconciled exactly to the SQL import source at DECIMAL(18,6).

## Important framing
Describe this as a personal synthetic-data portfolio case study. Do not present it as a production deployment at a real bank. Distinguish direct hands-on SQL/Power BI implementation from enterprise leadership experience in professional roles.
