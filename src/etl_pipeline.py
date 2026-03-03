import pandas as pd
import numpy as np
import os

RAW_DIR = "data/raw"
PROCESSED_DIR = "data/processed"

def run_etl():
    print("Starting ETL on new Hospital ER Dataset...")
    
    file_path = f"{RAW_DIR}/Hospital ER_Data.csv"
    if not os.path.exists(file_path):
        print(f"Error: Could not find {file_path}")
        return
        
    df = pd.read_csv(file_path)
    
    # Clean Column Names
    df.columns = df.columns.str.strip().str.lower().str.replace(' ', '_')
    
    # Data Cleaning and Type Casting
    df['patient_admission_date'] = pd.to_datetime(df['patient_admission_date'], format='%d-%m-%Y %H:%M')
    df['patient_satisfaction_score'] = pd.to_numeric(df['patient_satisfaction_score'], errors='coerce')
    df['patient_waittime'] = pd.to_numeric(df['patient_waittime'], errors='coerce')
    df['patient_admission_flag'] = df['patient_admission_flag'].astype(bool)
    
    # -------------------------------------------------------------------
    # Dimensional Modeling
    # -------------------------------------------------------------------
    print("Building Dimension: Patients")
    dim_patients = df[[
        'patient_id', 'patient_first_inital', 'patient_last_name', 
        'patient_gender', 'patient_age', 'patient_race'
    ]].drop_duplicates(subset=['patient_id'])
    
    print("Building Dimension: Departments")
    departments = df['department_referral'].dropna().unique()
    dim_departments = pd.DataFrame({
        'department_id': [f"D{i:03d}" for i in range(1, len(departments) + 1)],
        'department_name': departments
    })
    
    print("Building Fact: ER Admissions")
    # Join to get department_id
    fact_admissions = df.merge(
        dim_departments, 
        left_on='department_referral', 
        right_on='department_name', 
        how='left'
    )
    
    # Create an artificial admission_id for the fact table
    fact_admissions['admission_id'] = [f"A{i:08d}" for i in range(1, len(fact_admissions) + 1)]
    
    fact_admissions = fact_admissions[[
        'admission_id',
        'patient_id',
        'department_id',
        'patient_admission_date',
        'patient_admission_flag',
        'patient_satisfaction_score',
        'patient_waittime',
        'patients_cm'
    ]]
    
    # Add extracted date columns for partitioning later if needed
    fact_admissions['admission_day'] = fact_admissions['patient_admission_date'].dt.date
    fact_admissions['admission_hour'] = fact_admissions['patient_admission_date'].dt.hour
    
    os.makedirs(PROCESSED_DIR, exist_ok=True)
    
    # Format columns for Snowflake CSV Ingestion
    fact_admissions['patient_admission_date'] = fact_admissions['patient_admission_date'].dt.strftime('%Y-%m-%d %H:%M:%S')
    fact_admissions['patient_admission_flag'] = fact_admissions['patient_admission_flag'].replace({True: 'True', False: 'False'})
    fact_admissions['patient_satisfaction_score'] = fact_admissions['patient_satisfaction_score'].astype(str)
    fact_admissions['patient_waittime'] = fact_admissions['patient_waittime'].astype(str)

    # Save processed dimensions and facts
    dim_patients.to_csv(f"{PROCESSED_DIR}/dim_patients.csv", index=False)
    dim_departments.to_csv(f"{PROCESSED_DIR}/dim_departments.csv", index=False)
    fact_admissions.to_csv(f"{PROCESSED_DIR}/fact_admissions.csv", index=False)
    
    print("ETL Pipeline Complete. Generated dim_patients, dim_departments, and fact_admissions.")

if __name__ == "__main__":
    run_etl()
