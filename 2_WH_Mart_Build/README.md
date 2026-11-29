# 🏗️ Data Warehouse & Data Mart Development | SQL

A hands-on Data Engineering project focused on building a structured data warehouse and developing analytical data marts using SQL and DuckDB.

The pipeline starts with raw job posting CSV files stored in Google Cloud Storage, processes the data through ETL operations, and organizes it into a normalized star schema. From there, separate data marts are developed to support different analytical requirements.

![Data Pipeline Architecture](../Images/1_2_Project2_Data_Pipeline.png)

---

## 🧾 Project Summary

This project demonstrates the development of a data pipeline that takes raw source data and prepares it for structured analysis.

The main components include:

- ✅ **ETL Pipeline:** Developed a complete workflow to extract raw CSV data, transform it, and load it into a data warehouse.
- ✅ **Dimensional Modeling:** Designed a star schema consisting of fact tables, dimension tables, and bridge tables to represent many-to-many relationships.
- ✅ **Data Transformation:** Applied SQL transformations, data type conversions, and validation checks while preparing the data.
- ✅ **Data Mart Development:** Created dedicated data marts for flat queries, skill demand analysis, and priority job tracking.
- ✅ **Incremental Processing:** Implemented MERGE operations to handle changes in the priority mart without rebuilding the entire dataset.

---

## 🧩 Project Background & Objectives

The source job posting data is provided in CSV format through Google Cloud Storage. Although these files contain useful information, their original structure is not ideal for performing complex analytical queries.

Working with this data requires answering questions such as:

- Which technical skills are most frequently requested over time?
- How do hiring patterns differ across companies and locations?
- How do salary trends vary across job titles and technical skills?

To make these analyses easier, the data needs to be organized into a consistent and reusable structure.

**The Approach:**

I developed a data warehouse using a star schema to separate job posting records from their descriptive attributes. This provides a structured foundation for querying and analyzing the source data.

On top of the warehouse, I created specialized data marts that organize information according to different analytical requirements. These marts reduce the need for repeatedly writing complex joins and aggregations for common queries.

---

## 🧰 Tools & Technologies

- 🐤 **Database:** DuckDB, an analytical database engine with Google Cloud Storage integration through the `httpfs` extension.
- 🧮 **Query Language:** SQL, used for schema creation, data loading, and transformation.
- 📊 **Data Modeling:** Star schema with fact tables, dimension tables, and bridge tables.
- 🛠️ **Development Environment:** Visual Studio Code for SQL development and Terminal for executing DuckDB CLI commands.
- 🔧 **Pipeline Execution:** A master SQL script to organize and execute the warehouse and data mart build process.
- 📦 **Version Control:** Git and GitHub for managing and documenting SQL scripts.
- ☁️ **Cloud Storage:** Google Cloud Storage for hosting the original CSV datasets.

---

## 📂 Repository Structure

```text
2_DW_Mart_Build/
│
├── 01_create_tables_dw.sql        # Star schema table definitions
├── 02_load_schema_dw.sql          # GCS data extraction and loading
├── 03_create_flat_mart.sql        # Denormalized flat mart
├── 04_create_skills_mart.sql      # Skills demand mart
├── 05_create_priority_mart.sql    # Priority jobs mart
├── 06_update_priority_mart.sql    # Incremental priority mart updates
├── 07_create_company_mart.sql     # Company hiring mart (optional)
├── build_dw_marts.sql             # Master SQL execution script
└── README.md                      # Project documentation
```

---

## 🏗️ Pipeline Architecture

The pipeline follows a sequence of data processing steps. Raw job posting CSV files are retrieved from Google Cloud Storage, loaded into DuckDB, and organized into a normalized data warehouse.

The warehouse then acts as the source for building individual data marts. These marts provide prepared datasets for different analytical use cases and can be accessed by tools such as Excel, Power BI, Tableau, and Python.

![Data Pipeline Architecture](../Images/1_2_Project2_Data_Pipeline.png)

### 1. Data Warehouse

The central data warehouse is built using a star schema that separates job posting information from related company and skill attributes.

![Data Warehouse Schema](../Images/1_2_Data_Warehouse.png)

**Core Tables:**

- `job_postings_fact` – Stores job posting records and their associated attributes.
- `company_dim` – Contains information about companies.
- `skills_dim` – Stores technical skill details.
- `skills_job_dim` – Connects job postings with their associated skills through a many-to-many relationship.

**SQL Scripts:**

- [`01_create_tables_dw.sql`](./01_create_tables_dw.sql) – Creates the four core tables and defines the warehouse structure.
- [`02_load_schema_dw.sql`](./02_load_schema_dw.sql) – Retrieves CSV files from Google Cloud Storage and loads the data into the warehouse.

**Purpose:** Establish a centralized and structured source for analytical queries.

**Grain:** One row per job posting in the `job_postings_fact` table.

### 2. Flat Data Mart

The flat mart combines information from the warehouse tables into a single denormalized dataset.

![Flat Mart Schema](../Images/1_2_Flat_Mart.png)

**SQL Script:**

- [`03_create_flat_mart.sql`](./03_create_flat_mart.sql) – Joins the relevant warehouse tables to create a consolidated dataset.

**Purpose:** Simplify ad-hoc analysis by providing commonly required attributes in one table instead of repeatedly joining multiple tables.

**Grain:** One row per job posting, with the associated dimensions included.

### 3. Skills Data Mart

The skills mart organizes skill demand information into a time-based structure, making it easier to study how technical skill requirements change over time.

![Skills Mart Schema](../Images/1_2_Skills_Mart.png)

**SQL Script:**

- [`04_create_skills_mart.sql`](./04_create_skills_mart.sql) – Creates an aggregated dataset for analyzing skill demand across different months and job categories.

**Purpose:** Support time-series analysis of technical skills and their demand across job roles.

**Grain:** `skill_id + month_start_date + job_title_short`

**Key Features:**

- Tracks skill demand across different time periods.
- Uses additive measures such as counts and sums.
- Allows aggregated results to be further grouped by month or job title.

### 4. Priority Data Mart

The priority mart focuses on maintaining a dataset of selected job roles and their associated job postings. It also introduces incremental processing through SQL MERGE operations.

![Priority Mart Schema](../Images/1_2_Priority_Mart.png)

**SQL Scripts:**

- [`05_create_priority_mart.sql`](./05_create_priority_mart.sql) – Creates the initial priority jobs dataset and snapshot.
- [`06_update_priority_mart.sql`](./06_update_priority_mart.sql) – Applies incremental changes to the existing data using MERGE operations.

**Purpose:** Track selected job roles and their related job postings while supporting updates as the source data changes.

**Grain:** One row per job posting with an assigned priority level.

**Key Features:**

- Uses MERGE for incremental data processing.
- Handles new records and updates to existing records.
- Includes source-based handling of records that are no longer present.
- Demonstrates an upsert approach using INSERT, UPDATE, and DELETE conditions within a MERGE statement.

### 5. Company Data Mart (Optional)

The company mart extends the analytical capabilities of the warehouse by organizing hiring information around companies, job titles, locations, and time periods.

![Company Mart Schema](../Images/1_2_Company_Mart.png)

**SQL Script:**

- [`07_create_company_mart.sql`](./07_create_company_mart.sql) – Creates an aggregated dataset for analyzing company hiring activity.

**Purpose:** Analyze hiring trends across companies, job categories, locations, and months.

**Grain:** `company_id + job_title_short_id + location_id + month_start_date`

**Key Features:**

- Organizes hiring information across multiple dimensions.
- Uses bridge tables to represent many-to-many relationships, including company-location and job title relationships.
- Includes surrogate key generation through CTEs and self-joins.

**Note:** This mart is optional and can be built separately when company-level hiring analysis is required.

---

## 💻 Data Engineering Concepts Demonstrated

### ETL Pipeline Development

- **Extract:** Retrieved source CSV files from Google Cloud Storage using DuckDB's `httpfs` extension.
- **Transform:** Applied data normalization, type conversions using `CAST`, date transformations with `DATE_TRUNC`, and data quality filtering.
- **Load:** Created and populated warehouse tables using SQL operations, including repeatable `DROP TABLE IF EXISTS` patterns.
- **Incremental Processing:** Used MERGE statements to insert, update, and handle records that are no longer present in the source.
- **Orchestration:** Organized the execution of individual SQL scripts through a master file named `build_dw_marts.sql`.

### Dimensional Modeling

- **Star Schema:** Structured the warehouse around the `job_postings_fact` fact table and descriptive dimension tables such as `company_dim` and `skills_dim`.
- **Bridge Tables:** Used bridge structures such as `skills_job_dim`, `bridge_company_location`, and `bridge_job_title` to handle many-to-many relationships.
- **Grain Definition:** Defined the level of detail represented by records in the fact tables and aggregated marts.
- **Additive Measures:** Worked with counts and sums that can be aggregated across different dimensions.
- **Surrogate Keys:** Explored sequential ID generation using CTEs and self-joins in the optional company mart implementation.

### Advanced SQL Techniques

- **DDL Operations:** Used `CREATE TABLE`, `DROP TABLE`, and `CREATE SCHEMA` to define and manage database structures.
- **DML Operations:** Applied `INSERT INTO ... SELECT` with explicit column mapping to load data from source files.
- **MERGE Operations:** Implemented incremental updates using `MERGE INTO`, including `WHEN MATCHED`, `WHEN NOT MATCHED`, and `WHEN NOT MATCHED BY SOURCE` conditions.
- **CTEs:** Used Common Table Expressions to organize complex transformations and convert boolean indicators.
- **Date Functions:** Applied `DATE_TRUNC('month')` and `EXTRACT(quarter)` for date-based transformations.
- **String Functions:** Used `STRING_AGG` for combining values and `REPLACE` for string cleaning.
- **Conditional Logic:** Applied `CASE WHEN` to transform and aggregate indicators such as remote work, health insurance, and degree requirements.

### Data Quality & Pipeline Practices

- **Idempotency:** Applied repeatable execution patterns so scripts can be run again without unintentionally duplicating data.
- **Data Validation:** Used verification queries at different stages to check data loading and transformation results.
- **Type Safety:** Defined appropriate data types, including `VARCHAR`, `INTEGER`, `DOUBLE`, `BOOLEAN`, and `TIMESTAMP`.
- **Schema Organization:** Organized data marts into separate schemas: `flat_mart`, `skills_mart`, `priority_mart`, and `company_mart`.
- **Execution Feedback:** Used structured execution messages and progress reporting to make pipeline runs easier to follow.

---

## 📌 What I Learned

Working on this project gave me practical experience in connecting different parts of a data engineering workflow.

I learned how raw CSV files can be loaded from cloud storage, transformed through SQL, and organized into a relational data warehouse. I also gained a better understanding of dimensional modeling, including fact tables, dimension tables, bridge tables, and the importance of defining the grain of analytical datasets.

Building separate data marts helped me understand how warehouse data can be prepared for specific analytical requirements. Additionally, implementing MERGE operations introduced me to incremental data processing and the handling of changes in existing datasets.

Overall, this project helped me understand how individual SQL scripts can work together as part of a larger data pipeline, rather than functioning as isolated queries.

This is part of my ongoing journey into Data Engineering, where I continue developing practical skills through hands-on projects and implementation.