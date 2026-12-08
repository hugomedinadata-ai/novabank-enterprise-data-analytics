/*
NOVABANK | SQL SERVER BOOTSTRAP
Creates only the financial staging and target structures.
Does not drop, truncate, or alter existing objects.
*/
USE [NovaBank];
GO
IF SCHEMA_ID(N'fin') IS NULL EXEC(N'CREATE SCHEMA fin AUTHORIZATION dbo;');
GO
IF OBJECT_ID(N'stg.FactFinancials_Import',N'U') IS NULL
BEGIN
 CREATE TABLE stg.FactFinancials_Import(
  PeriodDate date NULL, BranchID varchar(10) NULL, Region nvarchar(50) NULL,
  FinancialCategory nvarchar(100) NULL, Amount decimal(18,6) NULL, Currency char(3) NULL
 );
END;
GO
IF OBJECT_ID(N'fin.FactFinancials',N'U') IS NULL
BEGIN
 CREATE TABLE fin.FactFinancials(
  PeriodDate date NOT NULL, BranchID varchar(10) NOT NULL, Region nvarchar(50) NOT NULL,
  FinancialCategory nvarchar(100) NOT NULL, Amount decimal(18,6) NOT NULL, Currency char(3) NOT NULL,
  CONSTRAINT PK_FactFinancials PRIMARY KEY(PeriodDate,BranchID,FinancialCategory)
 );
END;
GO
