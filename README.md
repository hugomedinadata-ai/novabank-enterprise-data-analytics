# NovaBank | End-to-End Banking Data & Business Intelligence Transformation

![Project](https://img.shields.io/badge/Project-Portfolio%20Case%20Study-142B45)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Data%20Engineering-CC2927)
![Power BI](https://img.shields.io/badge/Power%20BI-Executive%20Analytics-F2C811)
![Data](https://img.shields.io/badge/Data-Synthetic-success)

## Executive overview

NovaBank is an end-to-end banking data and analytics portfolio case study built with **synthetic data**. It demonstrates how to structure a controlled data lifecycle from source ingestion and staging through data quality, quarantine, core loading, reconciliation, analytical serving, and executive reporting.

The project is designed to show both engineering discipline and business value: reliable data processing, traceability, financial controls, and decision-oriented Power BI reporting.

> **Data disclaimer:** This is an educational portfolio simulation. All records and business entities are synthetic. No real bank, customer, account, transaction, or confidential institutional data is included.

## Business problem

Banking analytics needs more than dashboards. The information feeding management reports must be complete, consistent, traceable, reconciled, and explainable. NovaBank models a controlled pipeline that makes accepted and rejected records visible and provides reconciliation evidence before reporting.

## End-to-end solution

```text
Synthetic Sources
      |
      v
   Staging (stg)
      |
      v
 Data Quality (dq) -----> Quarantine / Review
      |                          |
      v                          v
 Core Target (dbo / fin) <--- Controlled resolution
      |
      v
 Audit & Reconciliation (audit)
      |
      v
 BI / Financial Views (bi / fin)
      |
      v
 Power BI Executive Reporting
```

Lifecycle: **Understand → Discover → Profile → Ingest → Transform → Reconcile → Serve → Monitor**.

## Portfolio scope

| Capability | What the case study demonstrates |
|---|---|
| Data Engineering | Source ingestion, staging, controlled loads, target modeling |
| Data Quality | Validation, exception classification, quarantine, review status |
| Data Reconciliation | Batch-level totals, record-level matching, count and amount controls |
| Financial Analytics | Portfolio, past-due balance, provisions, revenue, costs, net result, margin |
| BI & Executive Reporting | Executive overview, operational quality, financial intelligence, business performance |
| Governance & Traceability | Batch control, audit trail, explicit processing outcomes |

## Selected implementation results

### Transaction processing example

Two synthetic batches provide a controlled processing example:

| Metric | Result |
|---|---:|
| Records received | 13 |
| Records processed | 11 |
| Records quarantined | 2 |
| Processing rate | 84.62% |
| Quarantine rate | 15.38% |
| Reconciliation difference | 0 |

The control equation is:

`Source = Target + Quarantine`

For the two batches, the amount totals reconcile with a zero difference. Exceptions are retained with their rejection reasons rather than silently discarded.

### Financial data integration

The financial dataset contains **1,584 synthetic records**, covering **22 monthly periods** from January 2025 through October 2026, **12 branches**, **4 regions**, and **6 financial categories**.

A row-level source-to-target reconciliation was executed after correcting the target decimal precision to `DECIMAL(18,6)`. The validated comparison returned:
- 1,584 source rows and 1,584 target rows
- Zero duplicate business keys in the checked source and target
- Zero row-level reconciliation differences
- Zero aggregate amount differences by financial category
- Exact agreement for the Norte 2026 revenue, costs, and net result aggregation

The Norte 2026 aggregate used as a validation example is:
- Revenue: **207,172,551.312500 MXN**
- Costs: **194,637,924.625000 MXN**
- Net financial result: **12,534,626.687500 MXN**
- Financial margin: approximately **6.05%**

These results describe this synthetic case study only.

## Power BI report structure

1. **Executive Overview** — portfolio and financial KPIs.
2. **Data Operations & Quality** — received, processed, quarantined, batch reconciliation, and operational controls.
3. **Financial Intelligence** — loan portfolio, overdue portfolio, provisions, IMOR, product and branch analysis.
4. **Business Performance** — revenue, costs, net financial result, margin, and period/region analysis.

Screenshots and supporting evidence will be added under `evidence/` as the public portfolio package is assembled.

## Repository structure

```text
.
├── README.md
├── architecture/
│   └── architecture.mmd
├── docs/
│   ├── EXECUTIVE_SUMMARY.md
│   ├── FINAL_CLOSEOUT_AND_LIMITATIONS.md
│   ├── PROJECT_STATUS_AND_EVIDENCE.md
│   ├── QA_Source_Validation.md
│   ├── ROW_LEVEL_RECONCILIATION_GUIDE.md
│   ├── PowerBI_Measures.dax
│   └── PUBLISH_CHECKLIST.md
├── sql/
│   ├── 01_Bootstrap_FinancialTables.sql
│   ├── 02_Validate_And_Load_Financials.sql
│   ├── 03_PostLoad_Reconciliation_Diagnostic.sql
│   ├── 04_Source_To_Target_RowLevel_Reconciliation.sql
│   └── 05_Controlled_Precision_Correction.sql
├── data/
│   └── README.md
├── evidence/
│   └── README.md
├── interview/
│   └── INTERVIEW_STORY.md
└── presentation/
    └── README.md
```

## How to explore

- Start with this README for the business context and architecture.
- Review `architecture/architecture.mmd` for the logical data flow.
- Review the SQL scripts in sequence. The precision correction script is a controlled, historical remediation example; inspect its safeguards before considering execution in any environment.
- Review `docs/PowerBI_Measures.dax` for the principal analytical measures.
- Review the evidence and presentation folders for report screenshots and executive materials as they are added.

## Technical stack

- Microsoft SQL Server
- T-SQL
- Power BI
- DAX
- Power Query (M)
- CSV-based synthetic data integration
- Data modeling, data quality, reconciliation, and audit controls

## Important implementation notes

- The scripts are portfolio examples, not a production deployment package.
- Review database/schema names and object dependencies before running scripts.
- No server names, authentication details, passwords, tokens, or personal information should be committed.
- The Power BI report file may be maintained separately if its size or environment-specific connections make it unsuitable for source control.



## Executive visual
![NovaBank executive infographic](evidence/NovaBank_Executive_Infographic.svg)

## Technical artifacts
- [SQL bootstrap](sql/01_Bootstrap_FinancialTables.sql)
- [Controlled validation and load](sql/02_Validate_And_Load_Financials.sql)
- [Post-load financial diagnostic](sql/03_PostLoad_Reconciliation_Diagnostic.sql)
- [Source-to-target row-level reconciliation](sql/04_Source_To_Target_RowLevel_Reconciliation.sql)
- [Historical precision remediation — do not rerun](sql/05_Controlled_Precision_Correction.sql)
- [Power BI DAX measures](docs/PowerBI_Measures.dax)
- [Power Query QA examples](docs/PowerQuery_QA.m)
- [CSV import guide](docs/Import_CSV_to_SQL_Server.md)
- [Executive summary](docs/EXECUTIVE_SUMMARY.md)
- [Project closeout and limitations](docs/FINAL_CLOSEOUT_AND_LIMITATIONS.md)
- [Interview story](interview/INTERVIEW_STORY.md)

## Visual evidence and deliverables
The executive infographic above is a repository-native visual summary. The detailed Power BI screenshots, SQL execution screenshots, case-study PDF, and PowerPoint presentation are retained in the delivery package but are not yet attached to this GitHub repository because the available GitHub publishing connection supports text/code commits, not binary file transfer. The complete PBIX is intentionally excluded until its data connections and metadata are sanitized.

See [publication checklist](docs/PUBLISH_CHECKLIST.md) for the exact status.

## About this portfolio

This case study demonstrates an approach to connecting data engineering controls with financial and executive analytics. It is intended for technical reviewers, data leaders, hiring managers, and recruiters evaluating experience across Data Engineering, Data & Analytics, Data Quality, Governance, BI, and digital transformation.

---
**Author:** Hugo Medina  
**Portfolio:** [GitHub](https://github.com/hugomedinadata-ai)  
**Project:** [NovaBank repository](https://github.com/hugomedinadata-ai/novabank-enterprise-data-analytics)
