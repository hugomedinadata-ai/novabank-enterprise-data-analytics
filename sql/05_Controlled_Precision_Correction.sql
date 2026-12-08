/*
NOVABANK | CONTROLLED PRECISION CORRECTION
HISTORICAL REMEDIATION SCRIPT — DO NOT RE-RUN ON THE FINAL DATABASE.
The final target is already DECIMAL(18,6), and the pre-correction backup exists.
This script is retained as an auditable portfolio artifact, not as a routine load.
Source: dbo.[stg.FactFinancials_Import] (FLOAT Amount)
Target: fin.FactFinancials
*/
USE [NovaBank];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @ExpectedRows BIGINT=1584, @SourceRows BIGINT, @TargetRows BIGINT;
DECLARE @BackupName SYSNAME=N'FactFinancials_Backup_PrePrecisionFix_20261203';
IF OBJECT_ID(N'dbo.[stg.FactFinancials_Import]',N'U') IS NULL THROW 52001,'Source table not found.',1;
IF OBJECT_ID(N'fin.FactFinancials',N'U') IS NULL THROW 52002,'Target table not found.',1;
IF OBJECT_ID(N'fin.'+@BackupName,N'U') IS NOT NULL THROW 52003,'Backup already exists. Do not overwrite or rerun.',1;
SELECT @SourceRows=COUNT_BIG(*) FROM dbo.[stg.FactFinancials_Import];
SELECT @TargetRows=COUNT_BIG(*) FROM fin.FactFinancials;
IF @SourceRows<>@ExpectedRows THROW 52004,'Source count is not 1,584.',1;
IF @TargetRows<>@ExpectedRows THROW 52005,'Target count is not 1,584.',1;
IF OBJECT_ID('tempdb..#SourceFinancials') IS NOT NULL DROP TABLE #SourceFinancials;
SELECT PeriodDate,BranchID,Region,FinancialCategory,
 TRY_CONVERT(decimal(18,6),Amount) Amount,Currency
INTO #SourceFinancials
FROM dbo.[stg.FactFinancials_Import];
IF EXISTS(SELECT 1 FROM #SourceFinancials
 WHERE PeriodDate IS NULL OR BranchID IS NULL OR Region IS NULL OR FinancialCategory IS NULL OR Amount IS NULL OR Currency IS NULL)
 THROW 52006,'Source has NULL or non-convertible values.',1;
IF EXISTS(SELECT 1 FROM #SourceFinancials
 GROUP BY PeriodDate,BranchID,FinancialCategory HAVING COUNT_BIG(*)<>1)
 THROW 52007,'Source has duplicate business keys.',1;
IF EXISTS(SELECT 1 FROM fin.FactFinancials
 GROUP BY PeriodDate,BranchID,FinancialCategory HAVING COUNT_BIG(*)<>1)
 THROW 52008,'Target has duplicate business keys.',1;
-- Preserve the current target before any schema or data change.
DECLARE @BackupSQL nvarchar(max)=N'SELECT * INTO fin.'+QUOTENAME(@BackupName)+N' FROM fin.FactFinancials;';
EXEC sys.sp_executesql @BackupSQL;
BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @CurrentType sysname,@CurrentPrecision int,@CurrentScale int;
 SELECT @CurrentType=DATA_TYPE,@CurrentPrecision=NUMERIC_PRECISION,@CurrentScale=NUMERIC_SCALE
 FROM INFORMATION_SCHEMA.COLUMNS
 WHERE TABLE_SCHEMA=N'fin' AND TABLE_NAME=N'FactFinancials' AND COLUMN_NAME=N'Amount';
 IF @CurrentType<>N'decimal' OR @CurrentPrecision<>18 OR @CurrentScale<>6
  ALTER TABLE fin.FactFinancials ALTER COLUMN Amount decimal(18,6) NOT NULL;
 UPDATE T SET T.Region=S.Region,T.Amount=S.Amount,T.Currency=S.Currency
 FROM fin.FactFinancials T JOIN #SourceFinancials S
 ON S.PeriodDate=T.PeriodDate AND S.BranchID=T.BranchID AND S.FinancialCategory=T.FinancialCategory;
 INSERT INTO fin.FactFinancials(PeriodDate,BranchID,Region,FinancialCategory,Amount,Currency)
 SELECT S.PeriodDate,S.BranchID,S.Region,S.FinancialCategory,S.Amount,S.Currency
 FROM #SourceFinancials S
 WHERE NOT EXISTS(SELECT 1 FROM fin.FactFinancials T
  WHERE T.PeriodDate=S.PeriodDate AND T.BranchID=S.BranchID AND T.FinancialCategory=S.FinancialCategory);
 SELECT @TargetRows=COUNT_BIG(*) FROM fin.FactFinancials;
 IF @TargetRows<>@ExpectedRows THROW 52009,'Post-load target count is not 1,584.',1;
 IF EXISTS(
  SELECT 1 FROM #SourceFinancials S FULL OUTER JOIN fin.FactFinancials T
   ON T.PeriodDate=S.PeriodDate AND T.BranchID=S.BranchID AND T.FinancialCategory=S.FinancialCategory
  WHERE S.PeriodDate IS NULL OR T.PeriodDate IS NULL
   OR S.Region<>T.Region OR S.Currency<>T.Currency OR S.Amount<>T.Amount
 ) THROW 52010,'Row-level reconciliation failed.',1;
 COMMIT TRANSACTION;
 SELECT N'BACKUP' Dataset,@BackupName BackupTable,@TargetRows RowsInTarget;
 SELECT Region,YEAR(PeriodDate) ReportingYear,
  SUM(CASE WHEN FinancialCategory IN(N'Intereses ganados',N'Comisiones') THEN Amount ELSE CONVERT(decimal(18,6),0) END) Revenue,
  SUM(CASE WHEN FinancialCategory IN(N'Costo de fondeo',N'Gastos operativos',N'Provisiones',N'Impuestos') THEN Amount ELSE CONVERT(decimal(18,6),0) END) Costs
 FROM fin.FactFinancials WHERE Region=N'Norte' AND PeriodDate>='20260101' AND PeriodDate<'20270101'
 GROUP BY Region,YEAR(PeriodDate);
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
