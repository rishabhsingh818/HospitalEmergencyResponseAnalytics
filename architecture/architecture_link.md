# Architecture
👉 **[View the Interactive Mermaid Diagram Here](https://mermaid.ai/d/bfd4d9db-df53-41fc-b593-73ee9156672c)**

```mermaid
graph TD
    %% Data Sources
    subgraph Data Sources
        RAW_CSV[(Raw Hospital ER Dataset)]
    end

    %% Data Extraction & Transformation (Local/Python)
    subgraph ELT Pipeline
        RAW_CSV -->|Cleans & Models| PY_ETL[Python Pandas ETL]
        PY_ETL -->|Outputs Star Schema| PROCESSED_CSV[(Processed CSV Data)]
    end

    %% Distributed Processing
    subgraph Apache Spark Processing
        PROCESSED_CSV --> SPARK_BATCH[PySpark Batch Processing\nAggregated Data Cubes]
        PROCESSED_CSV --> SPARK_STREAM[PySpark Streaming\nRolling Time Windows]
        SPARK_BATCH --> PROCESSED_DATA[(Final Processed Files)]
        SPARK_STREAM --> PROCESSED_DATA
    end

    %% Data Warehouse
    subgraph Snowflake Data Warehouse
        PROCESSED_DATA -.-> SNOW_STAGE[Snowflake External Stage]
        SNOW_STAGE --> SNOW_DB[(Snowflake Star Schema)]
        SNOW_DB --> SNOW_SEC[RBAC & Data Masking]
        SNOW_DB --> SNOW_TIME[Time Travel & Clustering]
        SNOW_DB --> SNOW_ADV[Advanced SQL\nViews & Materialized Views]
    end

    %% Business Intelligence
    subgraph Visualization
        SNOW_ADV --> SNOW_DASH[Snowflake Native Dashboard\nInteractive Analytics]
    end
    
    %% Styling
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:2px;
    classDef storage fill:#dae8fc,stroke:#6c8ebf,stroke-width:2px;
    classDef compute fill:#d5e8d4,stroke:#82b366,stroke-width:2px;
    
    class RAW_CSV,PROCESSED_CSV,PROCESSED_DATA,SNOW_DB,SNOW_STAGE storage;
    class PY_ETL,SPARK_BATCH,SPARK_STREAM compute;
```

## Data Flow Description

1. **Data Source**: Raw CSV dataset containing actual Hospital, Patient, and ER Admissions records.
2. **Local ETL**: A Python Pandas script (`src/etl_pipeline.py`) cleans and transforms the raw dataset, separating it into a Star Schema (`dim_patients`, `dim_departments`, `fact_admissions`).
3. **Advanced Processing**: 
   - PySpark Batch (`src/spark_batch.py`) processes the dimensional models to generate aggregated analytical data cubes (e.g. departmental statistics and demographic analysis).
   - PySpark Streaming (`src/spark_streaming.py`) simulates real-time ER admissions processing using sliding time windows.
4. **Data Warehouse**: Snowflake ingests the data via external stages into a highly optimized Star Schema (Fact and Dimension tables). Advanced features like Time Travel, Clustering, Data Masking, and RBAC are implemented. Complex analytical queries are written using CTEs and Window functions.
5. **Visualization**: A Snowflake Native Dashboard provides interactive reporting and visualizations directly within the Snowflake ecosystem, leveraging the computed advanced views.
