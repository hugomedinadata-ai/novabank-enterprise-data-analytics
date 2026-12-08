# Row-Level Source-to-Target Reconciliation

## Objective
Validate that each financial source business key has an equivalent target row and that the amount is preserved at the defined decimal precision.

## Business key
The expected financial grain is:
`PeriodDate + BranchID + FinancialCategory`.

## Validation dimensions
1. Row counts by source and target.
2. Duplicate business keys in each layer.
3. Missing keys in target.
4. Extra keys in target.
5. Amount differences for matched keys.
6. Aggregated amount comparison by financial category.
7. Business-slice comparison (for example, Region = Norte and year = 2026).

## Expected acceptance criteria
- Same row count.
- No duplicate keys.
- No missing or extra keys.
- Zero amount difference at the agreed decimal scale.
- Aggregate amounts reconcile.

## Precision lesson
A target defined as DECIMAL(18,2) rounded imported fractional values. The target was corrected to DECIMAL(18,6), a controlled backup was retained, and target values were synchronized from the imported source before the diagnostic was rerun.

## Interpretation
Zero differences proves consistency between the inspected SQL import source and target. It does not prove that the import source itself retained precision from the original CSV if its data type or ingestion path had already introduced floating-point representation.
