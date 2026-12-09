-- =====================================================================
-- 02_load_data.sql
-- Loads the two CSV files into the Fabric Warehouse tables.
--
-- Step 1: In your Fabric workspace, create a Lakehouse and upload
--         data/campaigns.csv and data/weekly_performance.csv to its Files area.
-- Step 2: Copy each file's ABFS path (right-click the file > Properties)
--         and paste it into the FROM clauses below.
--
-- Easier alternative: in the Warehouse, use Get data > Upload files / New
-- dataflow and map the CSVs to the two tables created in 01_create_tables.sql.
-- =====================================================================

COPY INTO dbo.dim_campaign
FROM 'https://onelake.dfs.fabric.microsoft.com/<workspace>/<lakehouse>.Lakehouse/Files/campaigns.csv'
WITH (
    FILE_TYPE = 'CSV',
    FIRSTROW = 2          -- skip the header row
);

COPY INTO dbo.fact_weekly_performance
FROM 'https://onelake.dfs.fabric.microsoft.com/<workspace>/<lakehouse>.Lakehouse/Files/weekly_performance.csv'
WITH (
    FILE_TYPE = 'CSV',
    FIRSTROW = 2
);

-- Quick check: should return 8 and 208
SELECT COUNT(*) AS campaigns   FROM dbo.dim_campaign;
SELECT COUNT(*) AS weekly_rows FROM dbo.fact_weekly_performance;
