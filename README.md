# 📊 SQL Data Engineering Projects

A collection of hands-on Data Engineering projects focused on SQL, data analysis, data warehousing, ETL pipeline development, and dimensional modeling.

This repository documents my learning and practical implementation of Data Engineering concepts using real-world job market data. Each project focuses on a different stage of working with data, from exploring datasets and extracting insights to building structured data warehouses and analytical data marts.

---

## 🚀 Projects

### 1. 📊 Data Engineer Job Market Analysis | SQL

**Folder:** `1_EDA/`

An exploratory data analysis project focused on understanding the Data Engineer job market through SQL.

Using real-world job posting data, this project explores the relationship between technical skills, job demand, and salary potential to identify the most valuable skills for aspiring Data Engineers.

**Key Highlights:**
- Identified the most frequently demanded Data Engineering skills.
- Compared median salaries across different technical skills.
- Developed a scoring approach to identify optimal skills based on demand and salary potential.
- Analyzed relationships between job postings, companies, and technical skills.

**Technologies:** SQL, DuckDB, VS Code

📖 [Explore Project 1 Documentation](./1_EDA/README.md)

---

### 2. 🏗️ Data Warehouse & Mart Build | Production ETL Pipeline

**Folder:** `2_DW_Mart_Build/`

An end-to-end Data Engineering project that transforms raw CSV files from Google Cloud Storage into a structured data warehouse and specialized analytical data marts.

The project demonstrates how raw data can be extracted, transformed, organized into a star schema, and prepared for efficient analytical queries.

**Key Highlights:**
- Designed and implemented a star schema data warehouse.
- Built ETL processes to extract and load CSV data from Google Cloud Storage.
- Created analytical data marts for flat queries, skill demand, and priority job tracking.
- Implemented incremental updates using SQL MERGE operations.
- Applied data validation, idempotency, and structured pipeline execution.

**Technologies:** SQL, DuckDB, Google Cloud Storage, VS Code, Git & GitHub

📖 [Explore Project 2 Documentation](./2_DW_Mart_Build/README.md)

---

## 🛠️ Tools & Technologies

| Category | Technologies |
|---|---|
| Query Language | SQL |
| Database Engine | DuckDB |
| Cloud Storage | Google Cloud Storage |
| Data Analysis | Exploratory Data Analysis, Aggregations |
| Data Modeling | Star Schema, Fact & Dimension Tables, Bridge Tables |
| Data Engineering | ETL, Data Marts, Incremental Updates |
| Development | Visual Studio Code, DuckDB CLI |
| Version Control | Git & GitHub |

---

## 📂 Repository Structure

```text
SQL-Data-Engineering-Projects/
│
├── 1_EDA/
│   ├── SQL Analysis Scripts
│   └── README.md
│
├── 2_DW_Mart_Build/
│   ├── ETL & Data Warehouse Scripts
│   └── README.md
│
├── Images/
│   └── Project Documentation Images
│
└── README.md
```

Each project has its own README containing detailed explanations, implementation details, SQL scripts, architecture diagrams, and project-specific documentation.

---

## 🎯 Purpose of This Repository

My goal is to build practical Data Engineering skills by working on projects that demonstrate how data is explored, transformed, structured, and prepared for analytical use.

This repository is an ongoing learning journey, and I will continue adding projects as I explore more Data Engineering concepts and technologies.