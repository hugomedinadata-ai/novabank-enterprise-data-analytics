/*
NOVABANK | SOURCE-TO-TARGET ROW-LEVEL RECONCILIATION
Read-only diagnostic. No DML/DDL.
Source: dbo.[stg.FactFinancials_Import] (literal import-wizard table name)
Target: fin.FactFinancials
*/
USE [NovaBank];
GO
SET NOCOUNT ON;
IF OBJECT_ID(N'dbo.[stg.FactFinancials_Import]',N'U') IS NULL THROW 51001,'Preserved import source not found.',1;
IF OBJECT_ID(N'fin.FactFinancials',N'U') IS NULL THROW 51002,'Canonical target not found.',1;
;WITH S AS(
 SELECT PeriodDate,BranchID,Region,FinancialCategory,Amount,Currency,
 COUNT_BIG(*) OVER(PARTITION BY PeriodDate,BranchID,FinancialCategory) KeyCount
 FROM dbo.[stg.FactFinancials_Import]
),T AS(
 SELECT PeriodDate,BranchID,Region,FinancialCategory,Amount,Currency,
 COUNT_BIG(*) OVER(PARTITION BY PeriodDate,BranchID,FinancialCategory) KeyCount
 FROM fin.FactFinancials
)
SELECT N'SOURCE' Dataset,COUNT_BIG(*) RowsTotal,SUM(CASE WHEN KeyCount>1 THEN 1 ELSE 0 END) RowsInDuplicateKeys FROM S
UNION ALL SELECT N'TARGET',COUNT_BIG(*),SUM(CASE WHEN KeyCount>1 THEN 1 ELSE 0 END) FROM T;
;WITH S AS(
 SELECT PeriodDate,BranchID,Region,FinancialCategory,Amount,Currency FROM dbo.[stg.FactFinancials_Import]
),T AS(
 SELECT PeriodDate,BranchID,Region,FinancialCategory,Amount,Currency FROM fin.FactFinancials
)
SELECT COALESCE(S.PeriodDate,T.PeriodDate) PeriodDate,
 COALESCE(S.BranchID,T.BranchID) BranchID,
 COALESCE(S.FinancialCategory,T.FinancialCategory) FinancialCategory,
 S.Region SourceRegion,T.Region TargetRegion,S.Amount SourceAmount,T.Amount TargetAmount,
 CASE WHEN S.PeriodDate IS NULL THEN N'MISSING_IN_SOURCE'
      WHEN T.PeriodDate IS NULL THEN N'MISSING_IN_TARGET' ELSE N'VALUE_MISMATCH' END ReconciliationStatus
FROM S FULL OUTER JOIN T
 ON S.PeriodDate=T.PeriodDate AND S.BranchID=T.BranchID AND S.FinancialCategory=T.FinancialCategory
WHERE S.PeriodDate IS NULL OR T.PeriodDate IS NULL
 OR ISNULL(S.Region,N'')<>ISNULL(T.Region,N'')
 OR ISNULL(S.Currency,N'')<>ISNULL(T.Currency,N'')
 OR ISNULL(S.Amount,0)<>ISNULL(T.Amount,0)
ORDER BY PeriodDate,BranchID,FinancialCategory;
;WITH S AS(
 SELECT FinancialCategory,COUNT_BIG(*) SourceRows,SUM(Amount) SourceAmount
 FROM dbo.[stg.FactFinancials_Import] GROUP BY FinancialCategory
),T AS(
 SELECT FinancialCategory,COUNT_BIG(*) TargetRows,SUM(Amount) TargetAmount
 FROM fin.FactFinancials GROUP BY FinancialCategory
)
SELECT COALESCE(S.FinancialCategory,T.FinancialCategory) FinancialCategory,
 S.SourceRows,T.TargetRows,S.SourceAmount,T.TargetAmount,
 ISNULL(T.TargetAmount,0)-ISNULL(S.SourceAmount,0) AmountDifference
FROM S FULL OUTER JOIN T ON S.FinancialCategory=T.FinancialCategory
ORDER BY FinancialCategory;
GO
