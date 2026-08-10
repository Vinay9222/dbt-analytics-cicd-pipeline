# 🚀 dbt Databricks Analytics & CI/CD Pipeline

[![dbt Core](https://img.shields.io/badge/dbt--Core-v1.12.0-orange?logo=dbt)](https://docs.getdbt.com/)
[![Databricks](https://img.shields.io/badge/Databricks-SQL_Warehouse-red?logo=databricks)](https://databricks.com/)
[![Python](https://img.shields.io/badge/Python-3.11+-blue?logo=python)](https://python.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

An enterprise-ready **dbt (data build tool)** project built on top of **Databricks SQL Lakehouse Architecture**. This repository features a Medallion Architecture (Bronze $\rightarrow$ Silver $\rightarrow$ Gold), automated Type-2 Slowly Changing Dimensions (SCD Type-2 Snapshots), Jinja macros, dynamic multi-environment configurations (`dev` vs `prod`), and CI/CD readiness.

---

## 🏗️ Architecture Overview

```mermaid
flowchart LR
    subgraph Raw ["📥 Raw Data Layer"]
        A[(Databricks Source Schema)]
    end

    subgraph Bronze ["🥉 Bronze Layer (Ingestion)"]
        B1[bronze_customers]
        B2[bronze_date]
        B3[bronze_product]
        B4[bronze_returns]
        B5[bronze_sales]
        B6[bronze_stores]
    end

    subgraph Silver ["🥈 Silver Layer (Transformations)"]
        S1[silver_silverlayer]
    end

    subgraph Gold ["🥇 Gold Layer (SCD Type-2 & Marts)"]
        G1[gold_item Snapshot]
    end

    A --> B1 & B2 & B3 & B4 & B5 & B6
    B1 & B3 & B5 --> S1
    B3 --> G1
```

---

## ✨ Key Features

- **🥉 Medallion Data Architecture**: Structured data pipeline dividing raw sources into Bronze (Raw views/tables), Silver (Cleaned/Joined CTEs), and Gold (Marts & Snapshots).
- **⏱️ SCD Type-2 Change Tracking**: Automated snapshotting ([`gold_item`](file:///C:/Users/vinay/Desktop/DBT/dbt_tutorial/snapshots/goldesnap.yml)) tracking historical changes on dimensions using the dbt `check` strategy.
- **🔄 Dynamic Multi-Environment Mapping**: Environment-aware `sources.yml` configuration using Jinja expressions to seamlessly handle catalog and table name variations between `dev` (`dim_date`, `fact_sales`) and `prod` (`date`, `sales`, `return`).
- **🧮 Reusable Jinja Macros & Analyses**: Dynamic SQL compilation using custom macros (e.g., [`multiply.sql`](file:///C:/Users/vinay/Desktop/DBT/dbt_tutorial/macros/multiply.sql)) and Jinja template analyses.
- **🔒 Production-Grade Security**: Zero hardcoded secrets, using environment variables (`DBT_DATABRICKS_TOKEN`) and Git Push Protection compliance.

---

## 📂 Repository Structure

```text
DBT/
├── .vscode/                 # VS Code extension & python interpreter configurations
├── dbt_tutorial/            # Core dbt project directory
│   ├── analyses/            # Compiled Jinja SQL queries & exploratory scripts
│   ├── macros/              # Reusable SQL macros (e.g. multiply.sql)
│   ├── models/              # Medallion data models
│   │   ├── bronze/          # Bronze ingestion models & properties.yml
│   │   ├── silver/          # Silver transformation models
│   │   └── source/          # Multi-environment sources.yml definitions
│   ├── snapshots/           # SCD Type-2 snapshot configurations (goldesnap.yml)
│   ├── dbt_project.yml      # Main dbt project configuration file
│   ├── profiles.yml         # Target profile configuration (dev & prod targets)
│   └── .gitignore           # Git ignore settings protecting sensitive tokens
├── requirements.txt         # Python package dependencies
├── pyproject.toml           # Project dependencies & tooling configuration
└── README.md                # Project documentation
```

---

## 🚀 Quick Start Guide

### 1. Prerequisites

- **Python 3.11+** installed
- Access to a **Databricks Workspace** and active **SQL Warehouse**
- Databricks Personal Access Token (PAT)

### 2. Local Environment Setup

Clone the repository and set up a virtual environment:

```bash
git clone https://github.com/Vinay9222/dbt-analytics-cicd-pipeline.git
cd DBT

# Create & activate virtual environment
python -m venv .venv
# On Windows PowerShell:
.venv\Scripts\Activate.ps1

# Install required dependencies
pip install -r requirements.txt
```

### 3. Profile Setup (`profiles.yml`)

Configure your connection profile in `~/.dbt/profiles.yml` or within `dbt_tutorial/profiles.yml`:

```yaml
dbt_tutorial:
  outputs:
    dev:
      type: databricks
      catalog: dbt_toturial
      schema: default
      host: dbc-3a4a83a3-43a3.cloud.databricks.com
      http_path: /sql/1.0/warehouses/YOUR_WAREHOUSE_ID
      token: "{{ env_var('DBT_DATABRICKS_TOKEN') }}"
      threads: 4
    prod:
      type: databricks
      catalog: tutorial_prod
      schema: default
      host: dbc-3a4a83a3-43a3.cloud.databricks.com
      http_path: /sql/1.0/warehouses/YOUR_WAREHOUSE_ID
      token: "{{ env_var('DBT_DATABRICKS_TOKEN') }}"
      threads: 4
  target: dev
```

Set your token as an environment variable:

```powershell
# PowerShell
$env:DBT_DATABRICKS_TOKEN="dapi_your_databricks_token"
```

---

## 🛠️ CLI Execution Commands

Run commands from the repository root:

| Command | Purpose |
| :--- | :--- |
| `dbt debug --project-dir dbt_tutorial` | Test connectivity & credentials to Databricks |
| `dbt compile --project-dir dbt_tutorial` | Compile all SQL models and Jinja templates |
| `dbt run --project-dir dbt_tutorial` | Execute SQL models and build views/tables |
| `dbt snapshot --project-dir dbt_tutorial` | Execute SCD Type-2 snapshots |
| `dbt build --project-dir dbt_tutorial` | Complete pipeline run (seed + run + snapshot + test) |
| `dbt build --project-dir dbt_tutorial --target prod` | Execute full pipeline against **Production** catalog |

---

## 🔄 Multi-Environment Support (`dev` vs `prod`)

Our [`sources.yml`](file:///C:/Users/vinay/Desktop/DBT/dbt_tutorial/models/source/sources.yml) handles table name variations between environments seamlessly:

| Source Model | Development (`target='dev'`) | Production (`target='prod'`) |
| :--- | :--- | :--- |
| `dim_date` | `dbt_toturial.source.dim_date` | `tutorial_prod.source.date` |
| `dim_store` | `dbt_toturial.source.dim_store` | `tutorial_prod.source.store` |
| `fact_sales` | `dbt_toturial.source.fact_sales` | `tutorial_prod.source.sales` |
| `fact_returns` | `dbt_toturial.source.fact_returns` | `tutorial_prod.source.return` |
| `dim_customer` | `dbt_toturial.source.dim_customer` | `tutorial_prod.source.dim_customer` |
| `dim_product` | `dbt_toturial.source.dim_product` | `tutorial_prod.source.dim_product` |

---

## 📜 License

Distributed under the MIT License. See `LICENSE` for more information.

---
Developed by **Vinay Chougale** for Databricks & dbt analytics engineering.
