-- ==============================================================================
-- 02: ADVANCED ANALYTICS QUERIES
-- ==============================================================================

USE DATABASE ER_ANALYTICS_DB;
USE SCHEMA CORE;

-- Query 1: CTE & Window Functions to rank departments by average wait time and volume
WITH DeptStats AS (
    SELECT 
        d.department_name,
        COUNT(f.admission_id) as total_admissions,
        AVG(f.patient_waittime) as avg_waittime,
        AVG(f.patient_satisfaction_score) as avg_satisfaction
    FROM fact_admissions f
    LEFT JOIN dim_departments d ON f.department_id = d.department_id
    GROUP BY d.department_name
)
SELECT 
    COALESCE(department_name, 'Unassigned') as department,
    total_admissions,
    ROUND(avg_waittime, 2) as avg_waittime,
    ROUND(avg_satisfaction, 2) as avg_satisfaction,
    RANK() OVER(ORDER BY avg_waittime DESC) as waittime_rank
FROM DeptStats
ORDER BY waittime_rank;


-- Query 2: Analyzing Admissions by Race and Age Demographics
SELECT 
    p.patient_race,
    CASE 
        WHEN p.patient_age < 18 THEN 'Pediatric (<18)'
        WHEN p.patient_age BETWEEN 18 AND 64 THEN 'Adult (18-64)'
        ELSE 'Senior (65+)'
    END as age_group,
    COUNT(f.admission_id) as total_admissions,
    AVG(f.patient_waittime) as avg_waittime
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY p.patient_race, age_group
ORDER BY p.patient_race, age_group;


-- Query 3: Daily Running Total (YTD equivalent) Admissions by Department using Window Functions
SELECT 
    d.department_name,
    f.admission_day,
    COUNT(f.admission_id) AS daily_admissions,
    SUM(COUNT(f.admission_id)) OVER (PARTITION BY d.department_id ORDER BY f.admission_day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_admissions
FROM fact_admissions f
LEFT JOIN dim_departments d ON f.department_id = d.department_id
GROUP BY d.department_name, d.department_id, f.admission_day
ORDER BY d.department_name, f.admission_day;
