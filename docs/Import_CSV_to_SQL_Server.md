# Importación del CSV a SQL Server (SSMS)

1. En SSMS, conecta a tu instancia autorizada de SQL Server y abre la base `NovaBank`.
2. Ejecuta `sql/01_Bootstrap_FinancialTables.sql`.
3. Clic derecho en `NovaBank` → **Tasks → Import Data**.
4. Data source: **Flat File Source**; selecciona `data/FactFinancials.csv`.
5. Configura delimitador coma, primera fila como encabezados y fecha `yyyy-MM-dd`.
6. Destination: SQL Server y base `NovaBank` en un entorno de desarrollo o pruebas.
7. Asigna el destino exactamente a `stg.FactFinancials_Import`.
8. Confirma los seis campos y tipos: date, varchar(10), nvarchar(50), nvarchar(100), decimal(18,6), char(3).
9. Comprueba que `SELECT COUNT(*) FROM stg.FactFinancials_Import;` devuelva 1,584.
10. Ejecuta `sql/02_Validate_And_Load_Financials.sql`.

**Importante:** no importes directamente en `fin.FactFinancials`; la promoción controlada la realiza el segundo script. Usa exclusivamente datos sintéticos y una instancia autorizada.
