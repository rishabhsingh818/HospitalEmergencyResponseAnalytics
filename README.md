# Hospital Emergency Response Analytics
*An End-to-End Data Engineering & Analytics Portfolio Project*

## 📊 Interactive Dashboard
You can view the final interactive Snowflake Native Dashboard visualizing the Emergency Response Analytics here:
👉 **[Hospital Emergency Response Analytics - Snowflake Dashboard]

(https://app.snowflake.com/ftbtadr/ym99044/#/hospital-emergency-response-analytics-dASGUyxiv)**



## Architecture
The data pipeline includes local transformations via Pandas, aggregated distributed computing via Apache PySpark, and a centralized Data Warehouse managed by Snowflake.

👉 **[View the Complete Architecture Diagram Here](https://mermaid.ai/d/bfd4d9db-df53-41fc-b593-73ee9156672c)**

See `architecture/architecture_diagram.md` for a complete visual representation of the data flow.



## Description
This project simulates a comprehensive data platform for analyzing hospital emergency responses. It encompasses data generation, local ETL with Python Pandas, distributed processing using Apache Spark (Batch and Streaming), and a highly optimized Snowflake Data Warehouse (Star Schema) leveraging advanced capabilities like Time Travel, Data Masking, RBAC, and complex SQL analytics.



## Project Structure
- `src/etl_pipeline.py`: A local Pandas-based ELT script cleaning raw CSVs and restructuring the ER data into a Star Schema.
- `src/spark_batch.py`: PySpark script mimicking large-scale distributed batch computing, joining facts and dimensions using broadcast joins, and writing aggregated analytical cubes to single CSVs.
- `src/spark_streaming.py`: A Mock PySpark Structured Streaming job listening for new ER admission files and calculating rolling aggregates over time sliding windows, outputting anomaly alerts.
- `sql/01_ddl_star_schema.sql`: Contains the CREATE DATABASE, SCHEMA, and initial TABLE definitions.
- `sql/02_advanced_analytics.sql`: Contains complex reporting queries (CTEs, Window logic).
- `sql/03_snowflake_concepts.sql`: Defines RBAC security privileges and Data Masking policies.
- `sql/04_performance_tuning.sql`: Deals with Warehouse instantiation, Clustering, and Time Travel settings.

## How to Run locally
Ensure you have Python 3.8+ installed, and ideally Apache Spark installed locally for PySpark.
Dependencies: `pip install pandas numpy pyspark`

1. **Run Local ETL:**
   ```bash
   python src/etl_pipeline.py
   ```
   *Reads the raw dataset from `data/raw/`, cleans it, and populates `data/processed/`.*

2. **Run Spark Batch Processing:**
   ```bash
   python src/spark_batch.py
   ```
   *Executes aggregation over the processed data and saves to `data/spark_output/`.*

3. **Run Spark Streaming (Mock Simulation):**
   ```bash
   python src/spark_streaming.py
   ```
   *Starts a listener. Will drop mock micro-batches and output sliding window aggregates to the console.*

4. **Snowflake Execution:**
   - Execute the four SQL scripts sequentially in a Snowflake worksheet (e.g., Snowsight):
     - `01_ddl_star_schema.sql` (Creates Database, Schema, Star Schema tables, & PySpark Cube tables)
     - `02_advanced_analytics.sql`
     - `03_snowflake_concepts.sql`
     - `04_performance_tuning.sql`
   - Use the Snowflake UI to upload the following CSVs into their respective tables:
     - From `data/processed/`: `dim_patients.csv`, `dim_departments.csv`, `fact_admissions.csv`
     - From `data/spark_output/`: `department_stats_cube.csv`, `patient_demographics_cube.csv`, `streaming_alerts.csv`

