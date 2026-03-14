# 🚗 Australian Fatal Crashes Data Warehouse

## Project Overview

This project involves building an end-to-end **Mini Data Warehouse** to analyze fatal road crashes in Australia. It integrates crash records, individual fatality details, and regional demographic data (population and dwelling counts by Local Government Area - LGA).

**The goal** of this project is to **transform raw**, **disparate** datasets into a clean, **analytics-ready Star Schema**, enabling efficient and accurate reporting in Business Intelligence tools.

## 📊 Dataset

**Source:** [Australian Road Deaths Database (public dataset)](https://www.bitre.gov.au/statistics/safety/fatal_road_crash_database).

**Time Period:** 1989–2024.

**Dictionary:** [Data Dictionary](https://aueprod01ckanstg.blob.core.windows.net/public-catalogue/96fa682f-995d-4d88-9d4a-17550d31f8b1/Australian%20Road%20Deaths%20Database%20Data%20Dictionary%20December%202025.pdf).

## 🛠️ Tech Stack

- **Cloud Data Warehouse:** Google BigQuery

- **Data Transformation:** dbt (data build tool) & SQL

- **BI & Visualization:** Power BI

## 🏗️ Data Architecture

The project strictly follows the **Medallion Architecture** (Bronze, Silver, Gold) to ensure data quality, scalability, and maintainability.

```text
 📄 DATA FILES (Local CSV/Excel)
    [ bitre_fatal_crash | bitre_fatality | dwelling_count_by_lag | population_estimate_by_lag ]
             │
             ▼ Upload Files (Manual Upload via BigQuery UI)
 ☁️ CLOUD DATA WAREHOUSE (Google BigQuery)
             │
 ════════════════════════════════════════════════════════════════════════
 🥉 BRONZE LAYER - RAW DATA (Dataset: fatal_crashes_australia)
 ════════════════════════════════════════════════════════════════════════
    (Raw, unprocessed data directly from source files)
    🗄️ bitre_fatal_crash
    🗄️ bitre_fatality
    🗄️ dwelling_count_by_lag
    🗄️ population_estimate_by_lag
             │
             ▼ dbt Transform (Clean, Rename, Cast Data Types)
 ════════════════════════════════════════════════════════════════════════
 🥈 SILVER LAYER - STAGING (Dataset: dbt_analytics_staging)
 ════════════════════════════════════════════════════════════════════════
    (Cleaned and standardized data, handled NULLs and naming conventions)
    📄 stg_fact_fatality_clean.sql
    📄 stg_fact_population.sql
    📄 stg_fact_population_dwelling.sql
             │
             ▼ dbt Transform & Aggregate (Generate Surrogate Keys, Star Schema)
 ════════════════════════════════════════════════════════════════════════
 🥇 GOLD LAYER - BUSINESS METRICS (Dataset: min-dwh-dataset)
 ════════════════════════════════════════════════════════════════════════
    (Analytics-ready data modeled in a Star Schema)

    [ DIMENSIONS ]                                [ FACTS ]
    🏷️ dim_location.sql                           📈 fact_fatal_crash.sql
    🏷️ dim_crash_person.sql                       📈 fact_fatality.sql
    🏷️ dim_date.sql
    🏷️ dim_fatal_crash_date_indicator.sql
    🏷️ dim_fatal_crash_vehicle_indicator.sql
             │
             ▼ Direct Query / Import Data
 ════════════════════════════════════════════════════════════════════════
 📊 DASHBOARDS & REPORTS (Power BI)
 ════════════════════════════════════════════════════════════════════════
    (Data Modeling, DAX, Visualizations)
```

## 🧩 Data Modeling (Star Schema)

![Overview](/assets/Diagram.png)

The Gold layer is structured using dimensional modeling techniques to optimize for analytical queries:

### Fact Tables

- **fact_fatal_crash:** Granularity is at the individual crash level. Contains metrics such as speed limits, number of fatalities, and regional demographic data.

- **fact_fatality:** Granularity is at the individual person level. Contains details about each victim involved in a crash.

### Dimension Tables

- **dim_location:** Standardized geographic data including State, National Remoteness Areas, and LGA names.

- **dim_crash_person:** Attributes related to the victims (age group, gender, road user type).

- **dim_date:** A dynamically generated date dimension for time-series analysis.
- **Junk Dimensions (dim_fatal_crash_date_indicator, dim_fatal_crash_vehicle_indicator):** Grouped low-cardinality boolean flags (e.g., Christmas period, bus involvement, heavy vehicle involvement) to keep the Fact tables narrow and optimized.

### 🚀 Key Engineering Techniques Applied

- **Surrogate Keys:** Implemented robust hashing using dbt_utils.generate_surrogate_key to safely handle composite keys and NULL values across different systems.

- **Junk Dimensions:** Consolidated multiple True/False indicators via CROSS JOIN to optimize storage and query performance.

- **Data Standardization:** Cleaned inconsistent categorical values (e.g., replacing -9 or Unknown with Undefined) and standardized LGA naming conventions in the Staging layer.

- **Data Lineage:** Fully documented pipeline utilizing {{ ref() }} functions to build a seamless dbt DAG.

### 💻 How to Run this Project

1. Clone the repository to your local machine.

2. Ensure you have dbt-bigquery installed and configured in your profiles.yml.

3. Install required packages (e.g., dbt_utils):

```bash
dbt deps
```

4. Run the models to build the data warehouse:

```bash
dbt run
```

5. Generate and view the data lineage documentation:

```bash
dbt docs generate
dbt docs serve
```

### 💡 Key Insights (2024 Data)

![Overview](/assets/dashboard.png)

The finalized data models power a **Power BI dashboard**, revealing critical risk factors and trends regarding road fatalities in Australia for the year 2024:

**High-Level Impact:** In 2024, there were 1.19K total fatal crashes resulting in 1.30K total fatalities.

**Demographic Vulnerability:** **Males** represent a **significant majority** of fatalities (74.67%). The most vulnerable **age group** is **adults aged 40-64** (400 fatalities), followed by the 26-39 age bracket (273 fatalities).

**Speed & Road Type:** Nearly **39%** of fatal crashes involved **high-speed zone**s, with the **average speed limit** across all incidents sitting at **~73.8 km/h**. _National or State Highways_ recorded the **highest volume of crashes (251)**, followed closely by Arterial and Local roads.

**Temporal Patterns**: The **peak hour** for fatal crashes is surprisingly in the early afternoon at **2:00 PM**. Throughout the year, **crashes peaked noticeably** in **November (122 crashes) and July (110 crashes)**.

**Geographical Distribution:** Spatial analysis indicates a **heavy concentration** of fatal crashes **along the eastern** and **south-eastern coastlines** of Australia.
