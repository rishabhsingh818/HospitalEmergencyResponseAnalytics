-- ==============================================================================
-- 04: PERFORMANCE TUNING & OPTIMIZATION
-- ==============================================================================

USE DATABASE ER_ANALYTICS_DB;
USE SCHEMA CORE;

-- 1. WAREHOUSE SCALING AND AUTO-SUSPEND
-- Example: To increase compute power for heavier workloads, you would use:
-- ALTER WAREHOUSE HOSPITAL_WH SET WAREHOUSE_SIZE='SMALL';


-- 2. MICRO-PARTITION CLUSTERING
-- Optimize Fact Table retrievals by clustering on commonly filtered keys
ALTER TABLE fact_admissions CLUSTER BY (admission_day, department_id);

-- Note: You can view clustering depth metrics using:
-- SELECT SYSTEM$CLUSTERING_DEPTH('fact_admissions');


-- 3. EXTENDED DATA RETENTION 
-- Optimize storage for Time Travel purposes (Enterprise functionality)
ALTER TABLE fact_admissions SET DATA_RETENTION_TIME_IN_DAYS = 30;
