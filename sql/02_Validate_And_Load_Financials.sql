/*
NOVABANK | CONTROLLED LOAD + DATA QUALITY + RECONCILIATION
Prerequisites: run 01, import synthetic CSV into stg.FactFinancials_Import.
*/
USE [NovaBank];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SELECT COUNT_BIG(*) RowsInStage,MIN(PeriodDate) FirstPeriod,MAX(PeriodDate) LastPeriod,
 COUNT(DISTINCT BranchID) Branches,COUNT(DISTINCT Region) Regions,
 COUNT(DISTINCT FinancialCategory) Categories,COUNT(DISTINCT Currency) Currencies,
 SUM(Amount) TotalAmount
FROM stg.FactFinancials_Import;
GO
SELECT * FROM stg.FactFinancials_Import
WHERE PeriodDate IS NULL OR BranchID IS NULL OR Region IS NULL
 OR FinancialCategory IS NULL OR Amount IS NULL OR Currency IS NULL;
GO
SELECT PeriodDate,BranchID,FinancialCategory,COUNT_BIG(*) DuplicateCount
FROM stg.FactFinancials_Import
GROUP BY PeriodDate,BranchID,FinancialCategory HAVING COUNT_BIG(*)>1;
GO
SELECT * FROM stg.FactFinancials_Import
WHERE Currency<>'MXN'
 OR FinancialCategory NOT IN(N'Intereses ganados',N'Comisiones',N'Costo de fondeo',N'Gastos operativos',N'Provisiones',N'Impuestos')
 OR PeriodDate<'20250101' OR PeriodDate>'20261031';
GO
SELECT BranchID FROM stg.FactFinancials_Import
GROUP BY BranchID HAVING COUNT(DISTINCT Region)<>1;
GO
IF (SELECT COUNT_BIG(*) FROM stg.FactFinancials_Import)<>1584
 THROW 51001,'Staging row count is not 1,584.',1;
IF EXISTS(SELECT 1 FROM stg.FactFinancials_Import
 WHERE PeriodDate IS NULL OR BranchID IS NULL OR Region IS NULL OR FinancialCategory IS NULL OR Amount IS NULL OR Currency IS NULL)
 THROW 51002,'Null values detected in staging.',1;
IF EXISTS(SELECT 1 FROM stg.FactFinancials_Import
 GROUP BY PeriodDate,BranchID,FinancialCategory HAVING COUNT_BIG(*)>1)
 THROW 51003,'Duplicate business key detected in staging.',1;
IF (SELECT COUNT(DISTINCT PeriodDate) FROM stg.FactFinancials_Import)<>22
 OR (SELECT COUNT(DISTINCT BranchID) FROM stg.FactFinancials_Import)<>12
 OR (SELECT COUNT(DISTINCT Region) FROM stg.FactFinancials_Import)<>4
 OR (SELECT COUNT(DISTINCT FinancialCategory) FROM stg.FactFinancials_Import)<>6
 OR (SELECT COUNT(DISTINCT Currency) FROM stg.FactFinancials_Import)<>1
 THROW 51004,'Unexpected dimensions, periods, categories, or currencies.',1;
IF EXISTS(SELECT 1 FROM stg.FactFinancials_Import WHERE Currency<>'MXN'
 OR FinancialCategory NOT IN(N'Intereses ganados',N'Comisiones',N'Costo de fondeo',N'Gastos operativos',N'Provisiones',N'Impuestos'))
 THROW 51005,'Unexpected currency or financial category.',1;
IF EXISTS(SELECT 1 FROM stg.FactFinancials_Import s JOIN fin.FactFinancials t
 ON t.PeriodDate=s.PeriodDate AND t.BranchID=s.BranchID AND t.FinancialCategory=s.FinancialCategory
 WHERE t.Region<>s.Region OR t.Amount<>s.Amount OR t.Currency<>s.Currency)
 THROW 51006,'Conflicting target values for existing business keys.',1;
GO
BEGIN TRY
 BEGIN TRANSACTION;
 INSERT INTO fin.FactFinancials(PeriodDate,BranchID,Region,FinancialCategory,Amount,Currency)
 SELECT s.PeriodDate,s.BranchID,s.Region,s.FinancialCategory,s.Amount,s.Currency
 FROM stg.FactFinancials_Import s
 WHERE NOT EXISTS(SELECT 1 FROM fin.FactFinancials t
  WHERE t.PeriodDate=s.PeriodDate AND t.BranchID=s.BranchID AND t.FinancialCategory=s.FinancialCategory);
 IF (SELECT COUNT_BIG(*) FROM fin.FactFinancials)<>1584
  THROW 51007,'Target row count is not 1,584 after promotion.',1;
 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
SELECT COUNT_BIG(*) TargetRows,COUNT(DISTINCT PeriodDate) Periods,COUNT(DISTINCT BranchID) Branches,
 COUNT(DISTINCT Region) Regions,COUNT(DISTINCT FinancialCategory) Categories,
 COUNT(DISTINCT Currency) Currencies,SUM(Amount) GrossAmount
FROM fin.FactFinancials;
GO
WITH F AS(
 SELECT Region,YEAR(PeriodDate) ReportingYear,
  SUM(CASE WHEN FinancialCategory IN(N'Intereses ganados',N'Comisiones') THEN Amount ELSE 0 END) Revenue,
  SUM(CASE WHEN FinancialCategory IN(N'Costo de fondeo',N'Gastos operativos',N'Provisiones',N'Impuestos') THEN Amount ELSE 0 END) Costs
 FROM fin.FactFinancials GROUP BY Region,YEAR(PeriodDate)
)
SELECT Region,ReportingYear,Revenue,Costs,Revenue-Costs NetResult,
 CAST(100.0*(Revenue-Costs)/NULLIF(Revenue,0) AS decimal(9,4)) MarginPct
FROM F ORDER BY ReportingYear,Region;
GO
