# QA — Source Validation

## Transaction batches
| Batch | Staging records | Target records | Quarantine records | Staging amount | Target amount | Quarantine amount | Difference |
|---|---:|---:|---:|---:|---:|---:|---:|
| NB_20261128_001 | 5 | 4 | 1 | 7,500 | 6,700 | 800 | 0 |
| NB_20261129_002 | 8 | 7 | 1 | 13,200 | 12,600 | 600 | 0 |
| **Total** | **13** | **11** | **2** | **20,700** | **19,300** | **1,400** | **0** |

Control: staging amount = target amount + quarantine amount.

## Financial dataset
- Rows: 1,584
- Monthly periods: 22 (2025-01-31 through 2026-10-31)
- Branches: 12
- Regions: 4
- Categories: 6
- Currency: MXN
- Expected full grid: 22 × 12 × 6 = 1,584 rows

## Source-to-target checks
- Source rows: 1,584
- Target rows: 1,584
- Duplicate business keys: 0
- Row-level differences: 0
- Category aggregate amount differences: 0
- Norte 2026 source/target revenue, costs and net result: exact match at DECIMAL(18,6) scale

## Caveat
The financial import source was represented in SQL Server as FLOAT. The target amount was aligned to DECIMAL(18,6) and reconciled to that imported source. The check proves source-to-target consistency at the available imported precision; it does not restore precision already lost before or during source import.
