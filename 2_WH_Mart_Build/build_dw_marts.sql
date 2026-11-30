-- duckdb dw_marts.duckdb -c ".read build_dw_marts.sql"

-- STEP 1: DW - Create star schema tables

.read 01_create_table_dw.sql

-- STEP 2: DW - Load data from csv files into tables
.read 02_load_schema_dw.sql

-- STEP 3: Mart - Create flat mart
.read 03_create_flat_mart.sql

-- STEP 4: Mart - Create skills demand mart
.read 04_create_skills_mart.sql

-- STEP 5: Mart - Create priority mart
.read 05_create_priority_mart.sql

-- STEP 6: Mart - Update priority mart
.read 06_update_priority_mart.sql

-- STEP 7: Mart - Create company mart
.read 07_create_company_mart.sql