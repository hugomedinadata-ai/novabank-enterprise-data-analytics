/*
NOVABANK | POST-LOAD RECONCILIATION DIAGNOSTIC
Read-only diagnostic for Norte / 2026. No DML is performed.
*/
USE [NovaBank];
GO
DECLARE @Region nvarchar(50)=N'Norte', @StartDate date='20260101', @EndDate date='20270101';
SELECT FinancialCategory,COUNT_BIG(*) Records,SUM(Amount) CategoryAmount
FROM fin.FactFinancials
WHERE Region=@Region AND PeriodDate>=@StartDate AND PeriodDate<@EndDate
GROUP BY FinancialCategory ORDER BY FinancialCategory;
SELECT COUNT_BIG(*) TotalRecords,
 SUM(CASE WHEN FinancialCategory IN(N'Intereses ganados',N'Comisiones') THEN Amount ELSE CONVERT(decimal(18,6),0) END) Revenue,
 SUM(CASE WHEN FinancialCategory IN(N'Costo de fondeo',N'Gastos operativos',N'Provisiones',N'Impuestos') THEN Amount ELSE CONVERT(decimal(18,6),0) END) Costs,
 SUM(CASE WHEN FinancialCategory IN(N'Intereses ganados',N'Comisiones') THEN Amount ELSE CONVERT(decimal(18,6),0) END)
 - SUM(CASE WHEN FinancialCategory IN(N'Costo de fondeo',N'Gastos operativos',N'Provisiones',N'Impuestos') THEN Amount ELSE CONVERT(decimal(18,6),0) END) NetResult
FROM fin.FactFinancials
WHERE Region=@Region AND PeriodDate>=@StartDate AND PeriodDate<@EndDate;
WITH CategoryTotals AS(
 SELECT
 SUM(CASE WHEN FinancialCategory IN(N'Intereses ganados',N'Comisiones') THEN Amount ELSE CONVERT(decimal(18,6),0) END) Revenue,
 SUM(CASE WHEN FinancialCategory IN(N'Costo de fondeo',N'Gastos operativos',N'Provisiones',N'Impuestos') THEN Amount ELSE CONVERT(decimal(18,6),0) END) Costs
 FROM fin.FactFinancials
 WHERE Region=@Region AND PeriodDate>=@StartDate AND PeriodDate<@EndDate
)
SELECT Revenue,Costs,Revenue-Costs NetResult,
 CAST(100.0*(Revenue-Costs)/NULLIF(Revenue,0) AS decimal(9,4)) MarginPct
FROM CategoryTotals;
GO
