-- ==============================================================================
-- 01: DDL & STAR SCHEMA DESIGN
-- ==============================================================================

CREATE WAREHOUSE IF NOT EXISTS HOSPITAL_WH WITH WAREHOUSE_SIZE='X-SMALL' AUTO_SUSPEND = 60;

CREATE DATABASE IF NOT EXISTS ER_ANALYTICS_DB;
USE DATABASE ER_ANALYTICS_DB;
CREATE SCHEMA IF NOT EXISTS CORE;
USE SCHEMA CORE;

-- Dimension Table: Departments
CREATE OR REPLACE TABLE dim_departments (
    department_id STRING PRIMARY KEY,
    department_name STRING
);

-- Dimension Table: Patients
CREATE OR REPLACE TABLE dim_patients (
    patient_id STRING PRIMARY KEY,
    patient_first_inital STRING,
    patient_last_name STRING,
    patient_gender STRING,
    patient_age INT,
    patient_race STRING
);

-- Fact Table: ER Admissions
-- If you just want to delete the data without dropping the schema:
-- TRUNCATE TABLE fact_admissions;

CREATE OR REPLACE TABLE fact_admissions (
    admission_id STRING PRIMARY KEY,
    patient_id STRING,
    department_id STRING,
    patient_admission_date STRING,
    patient_admission_flag BOOLEAN,
    patient_satisfaction_score STRING,
    patient_waittime STRING,
    patients_cm INT,
    admission_day DATE,
    admission_hour INT,
    FOREIGN KEY (patient_id) REFERENCES dim_patients(patient_id),
    FOREIGN KEY (department_id) REFERENCES dim_departments(department_id)
);

-- ==============================================================================
-- AGGREGATED SPARK DATA CUBES (PySpark Outputs)
-- ==============================================================================
-- PySpark Batch Output 1
CREATE OR REPLACE TABLE department_stats_cube (
    department_name STRING,
    total_admissions INT,
    avg_waittime STRING,
    avg_satisfaction STRING
);

-- PySpark Batch Output 2
CREATE OR REPLACE TABLE patient_demographics_cube (
    patient_race STRING,
    patient_gender STRING,
    total_admissions INT,
    avg_waittime STRING
);

-- PySpark Streaming Simulator Output
CREATE OR REPLACE TABLE streaming_alerts_cube (
    time_window STRING,
    department_id STRING,
    daily_admissions INT
);
