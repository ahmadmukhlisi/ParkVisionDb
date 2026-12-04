from pyspark.sql.types import (
    StructType, StructField, StringType, BooleanType, DoubleType, ArrayType
)
from pyspark.sql.functions import col, current_timestamp, lit
import sys
from spark import spark

TARGET = "rest_prod.master.dim_parking_rate"
MBSJ_DAYS = ["mon", "tue", "wed", "thu", "fri"]

schema = StructType([
    StructField("council_id", StringType(), False),
    StructField("zone_name", StringType(), True),
    StructField("start_operating_hour", StringType(), True),
    StructField("end_operating_hour", StringType(), True),
    StructField("operating_days", ArrayType(StringType()), True),
    StructField("available_2hr_pass", BooleanType(), True),
    StructField("available_week_pass", BooleanType(), True),
    StructField("available_monthly_pass", BooleanType(), True),
    StructField("rate_30_mins", DoubleType(), True),
    StructField("rate_1_hr", DoubleType(), True),
    StructField("rate_day", DoubleType(), True),
    StructField("rate_week", DoubleType(), True),
    StructField("rate_month", DoubleType(), True),
])

rows = [
    ("MBSJ", "BPP JALAN PUTERI 2",    "08:00:00", "18:00:00", MBSJ_DAYS, True,  False, True, 0.53, 0.53, 4.24, None, 84.8),
    ("MBSJ", "BPP JALAN PUTERI 5",    "08:00:00", "18:00:00", MBSJ_DAYS, True,  False, True, 0.53, 0.53, 4.24, None, 84.8),
    ("MBSJ", "BPP JALAN PUTERI 4-6",  "08:00:00", "18:00:00", MBSJ_DAYS, True,  False, True, 0.53, 0.53, 4.24, None, 84.8),
    ("MBSJ", "BPP JALAN PUTERI 4-7",  "08:00:00", "18:00:00", MBSJ_DAYS, True,  False, True, 0.53, 0.53, 4.24, None, 84.8),
    ("MBSJ", "BPP JALAN PUTERI 7-13", "08:00:00", "18:00:00", MBSJ_DAYS, False, False, True, None, 0.53, 4.24, None, 84.8),
]

new_df = (
    spark.createDataFrame(rows, schema)
    .withColumn("created_at", current_timestamp())
    .withColumn("updated_at", current_timestamp())
)

new_df.show(100, truncate=False)

existing = spark.table(TARGET).filter(col("council_id") == "MBSJ").count()
if existing > 0:
    raise RuntimeError(f"{TARGET} already has {existing} MBSJ rows - not appending again")

new_df.writeTo(TARGET).overwrite(lit(True))