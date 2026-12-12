"""Shared helpers: Spark session, single-file CSV writer, audit utilities."""
import os
import shutil
import sys
from pathlib import Path

from pyspark.sql import SparkSession

import config

def get_spark(app_name: str) -> SparkSession:
    os.environ.setdefault("PYSPARK_PYTHON", sys.executable)
    os.environ.setdefault("PYSPARK_DRIVER_PYTHON", sys.executable)
    if config.SPARK_LOCAL_DIR:
        Path(config.SPARK_LOCAL_DIR).mkdir(parents=True, exist_ok=True)
    b = (SparkSession.builder.appName(app_name).master("local[*]")
         .config("spark.sql.session.timeZone", config.SPARK_TIMEZONE)
         .config("spark.driver.memory", config.SPARK_DRIVER_MEMORY)
         .config("spark.sql.shuffle.partitions", str(config.SPARK_SHUFFLE_PARTITIONS))
         .config("spark.sql.adaptive.enabled", "true")
         .config("spark.sql.legacy.timeParserPolicy", "CORRECTED"))
    if config.SPARK_LOCAL_DIR:
        b = b.config("spark.local.dir", config.SPARK_LOCAL_DIR)
    spark = b.getOrCreate()
    spark.sparkContext.setLogLevel("WARN")
    config.ensure_dirs()
    print(f"[spark] {app_name} | version {spark.version} | UI {spark.sparkContext.uiWebUrl}")
    return spark


def write_single_csv(df, out_file, header=True):
    """Write a (small) DataFrame as ONE named CSV file using Spark only."""
    out_file = Path(out_file)
    out_file.parent.mkdir(parents=True, exist_ok=True)
    tmp = out_file.parent / f"_tmp_{out_file.stem}"
    if tmp.exists():
        shutil.rmtree(tmp)
    df.coalesce(1).write.mode("overwrite").option("header", header).csv(str(tmp))
    parts = sorted(tmp.glob("part-*.csv"))
    if not parts:
        raise RuntimeError(f"No part file produced for {out_file}")
    if out_file.exists():
        out_file.unlink()
    shutil.move(str(parts[0]), str(out_file))
    shutil.rmtree(tmp, ignore_errors=True)
    print(f"[csv] wrote {out_file}")
    return out_file


def read_csv_header(spark, path):
    return spark.read.option("header", True).option("inferSchema", True).csv(str(path))


def monthly_files():
    files = sorted(Path(config.RAW_DIR).glob("*.parquet"))
    if len(files) != config.EXPECTED_MONTH_FILES:
        raise RuntimeError(f"Expected {config.EXPECTED_MONTH_FILES} monthly Parquet files in "
                           f"{config.RAW_DIR}; found {len(files)}")
    return files


def require(path, what):
    if not Path(path).exists():
        sys.exit(f"Missing {what}: {path}\nRun the earlier pipeline stage first.")
