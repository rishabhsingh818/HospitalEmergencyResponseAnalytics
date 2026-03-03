-- ==============================================================================
-- 03: SNOWFLAKE CORE CONCEPTS (Security, Governance, Time Travel)
-- ==============================================================================

USE DATABASE ER_ANALYTICS_DB;
USE SCHEMA CORE;

-- 1. ROLE-BASED ACCESS CONTROL (RBAC)
CREATE ROLE IF NOT EXISTS DATA_ENGINEER;
CREATE ROLE IF NOT EXISTS DATA_ANALYST;

GRANT USAGE ON WAREHOUSE HOSPITAL_WH TO ROLE DATA_ENGINEER;
GRANT USAGE ON WAREHOUSE HOSPITAL_WH TO ROLE DATA_ANALYST;
GRANT ALL PRIVILEGES ON SCHEMA CORE TO ROLE DATA_ENGINEER;
GRANT SELECT ON ALL TABLES IN SCHEMA CORE TO ROLE DATA_ANALYST;


-- 2. DATA MASKING (PII Protection)
CREATE OR REPLACE MASKING POLICY pii_name_mask AS (val string) RETURNS string ->
  CASE
    WHEN CURRENT_ROLE() IN ('DATA_ENGINEER', 'ACCOUNTADMIN') THEN val
    ELSE '***MASKED***'
  END;

-- Apply Masking Policy to the Patient Dimension Table
ALTER TABLE dim_patients MODIFY COLUMN patient_first_inital SET MASKING POLICY pii_name_mask;
ALTER TABLE dim_patients MODIFY COLUMN patient_last_name SET MASKING POLICY pii_name_mask;


-- 3. TIME TRAVEL
-- Querying deleted or modified data
-- Example: Retrieving fact_admissions data exactly as it was 1 hour ago
/*
SELECT * FROM fact_admissions AT(OFFSET => -60*60);
*/
