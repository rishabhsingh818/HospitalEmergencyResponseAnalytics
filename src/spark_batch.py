from pyspark.sql import SparkSession
from pyspark.sql.functions import col, avg, count, when, broadcast, desc
import os

PROCESSED_DIR = "data/processed"
OUTPUT_DIR = "data/spark_output"

def create_spark_session():
    return SparkSession.builder \
        .appName("Hospital_Analytics_Batch") \
        .master("local[*]") \
        .config("spark.sql.shuffle.partitions", "2") \
        .getOrCreate()

def run_batch_pipeline(spark):
    print("Reading Patient Dimension...")
    dim_patients = spark.read.csv(f"{PROCESSED_DIR}/dim_patients.csv", header=True, inferSchema=True)
    
    print("Reading Department Dimension...")
    dim_departments = spark.read.csv(f"{PROCESSED_DIR}/dim_departments.csv", header=True, inferSchema=True)
    
    print("Reading Admissions Fact Table...")
    fact_admissions = spark.read.csv(f"{PROCESSED_DIR}/fact_admissions.csv", header=True, inferSchema=True)
    
    # Advanced Transformation: Broadcast Join & Aggregation
    print("Performing Analytics & Aggregations...")
    
    # 1. Total admissions and average wait time per department
    # Joining fact table with dimension table using broadcast to optimize
    department_stats = fact_admissions.join(broadcast(dim_departments), "department_id", "left") \
        .groupBy("department_name") \
        .agg(
            count("admission_id").alias("total_admissions"),
            avg("patient_waittime").alias("avg_waittime"),
            avg("patient_satisfaction_score").alias("avg_satisfaction")
        ) \
        .orderBy(desc("total_admissions"))
        
    # 2. Admissions breakdown by patient race and gender
    patient_stats = fact_admissions.join(dim_patients, "patient_id") \
        .groupBy("patient_race", "patient_gender") \
        .agg(
            count("admission_id").alias("total_admissions"),
            avg("patient_waittime").alias("avg_waittime")
        ) \
        .orderBy(desc("total_admissions"))
        
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    
    print("Saving processed data cubes for BI consumption (as single CSVs)...")
    # Convert distributed dataframes to Pandas to output as a single clean CSV for Snowflake
    dept_pd = department_stats.toPandas()
    dept_pd['avg_waittime'] = dept_pd['avg_waittime'].astype(str)
    dept_pd['avg_satisfaction'] = dept_pd['avg_satisfaction'].astype(str)
    dept_pd.to_csv(f"{OUTPUT_DIR}/department_stats_cube.csv", index=False)
    
    pat_pd = patient_stats.toPandas()
    pat_pd['avg_waittime'] = pat_pd['avg_waittime'].astype(str)
    pat_pd.to_csv(f"{OUTPUT_DIR}/patient_demographics_cube.csv", index=False)
    
    print("Sample Output: Department Stats")
    department_stats.show(5, truncate=False)
    print("Batch processing complete.")

if __name__ == "__main__":
    try:
        spark = create_spark_session()
        spark.sparkContext.setLogLevel("ERROR")
        run_batch_pipeline(spark)
    except Exception as e:
        print(f"Error executing Spark batch job: {e}")
    finally:
        if 'spark' in locals():
            spark.stop()
