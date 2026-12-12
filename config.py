"""Central configuration for the NYC Yellow Taxi 2025 trip-duration project.

Every path, threshold and modelling constant lives here so that scripts stay
reproducible. Environment variables (NYC_TAXI_*) allow overrides for testing.
"""
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent

# ----------------------------------------------------------------- paths
RAW_DIR = Path(os.environ.get("NYC_TAXI_RAW_DIR", ROOT / "data/raw/yellow_taxi"))
EXPECTED_MONTH_FILES = int(os.environ.get("NYC_TAXI_EXPECTED_FILES", "12"))
REF_DIR = ROOT / "data/reference"
LOOKUP_CSV = REF_DIR / "taxi_zone_lookup.csv"
SHAPE_ZIP = REF_DIR / "taxi_zones.zip"
SHAPE_DIR = REF_DIR / "taxi_zones"
INTERIM_UNION = ROOT / "data/interim/yellow_taxi_2025_union"
CLEANED = ROOT / "data/processed/yellow_taxi_2025_cleaned"
FEATURES = ROOT / "data/processed/modelling_features"
SPLIT_ROOT = ROOT / "data/processed/model_split_70_15_15"
EXPORT_DIR = ROOT / "data/local_exports"
SQL_DIR = ROOT / "sql"
MODEL_DIR = ROOT / "models"
METRIC_DIR = ROOT / "results/metrics"
PRED_DIR = ROOT / "results/predictions"
ANALYSIS_DIR = ROOT / "results/analysis"
AUDIT_DIR = ROOT / "results/audit"
FIG_DIR = ROOT / "results/figures"
LOG_DIR = ROOT / "logs"

ALL_DIRS = [RAW_DIR, REF_DIR, INTERIM_UNION.parent, CLEANED.parent, EXPORT_DIR,
            SQL_DIR, MODEL_DIR, METRIC_DIR, PRED_DIR, ANALYSIS_DIR, AUDIT_DIR,
            FIG_DIR, LOG_DIR, ROOT / "tableau", ROOT / "reports", ROOT / "screenshots",
            ROOT / ".spark_tmp"]

# ----------------------------------------------------------------- spark
# Source timestamps are timezone-naive NYC wall-clock values (checked in
# 02_inspect_months.py). Running the Spark session in UTC makes Spark treat the
# wall-clock value as-is, so hour/weekday features are the local taxi hours and
# DST transitions cannot distort durations.
SPARK_TIMEZONE = "UTC"
SPARK_DRIVER_MEMORY = os.environ.get("SPARK_DRIVER_MEMORY", "8g")
SPARK_SHUFFLE_PARTITIONS = int(os.environ.get("SPARK_SHUFFLE_PARTITIONS", "64"))
SPARK_LOCAL_DIR = os.environ.get("SPARK_LOCAL_DIR", str(ROOT / ".spark_tmp"))

# ----------------------------------------------------------------- study scope
STUDY_START = "2025-01-01 00:00:00"   # inclusive
STUDY_END = "2026-01-01 00:00:00"     # exclusive

# Official 2025 data-dictionary fields (canonical names and types).
CANONICAL_SCHEMA = [
    ("VendorID", "long"), ("tpep_pickup_datetime", "timestamp"),
    ("tpep_dropoff_datetime", "timestamp"), ("passenger_count", "long"),
    ("trip_distance", "double"), ("RatecodeID", "long"),
    ("store_and_fwd_flag", "string"), ("PULocationID", "long"),
    ("DOLocationID", "long"), ("payment_type", "long"), ("fare_amount", "double"),
    ("extra", "double"), ("mta_tax", "double"), ("tip_amount", "double"),
    ("tolls_amount", "double"), ("improvement_surcharge", "double"),
    ("total_amount", "double"), ("congestion_surcharge", "double"),
    ("airport_fee", "double"), ("cbd_congestion_fee", "double"),
]

# Supplied pre-cleaning row counts (reconciliation only; never reported as verified)
SUPPLIED_MONTH_COUNTS = {
    "2025-01": 3475226, "2025-02": 3577543, "2025-03": 4145257, "2025-04": 3970553,
    "2025-05": 4591845, "2025-06": 4322960, "2025-07": 3898963, "2025-08": 3574091,
    "2025-09": 4251015, "2025-10": 4428699, "2025-11": 4181444, "2025-12": 4305006,
}

# ----------------------------------------------------------------- cleaning rules
# Review scripts/04a_profile_data.py before changing domain limits. Duration
# outliers are handled by the target-only IQR rule below; None disables an
# additional duration cap.
MAX_DURATION_MINUTES = None
MAX_TRIP_DISTANCE_MILES = 100.0
EXCLUDE_NONPOSITIVE_DISTANCE = True
MAX_PASSENGER_COUNT = 9
REMOVE_EXACT_DUPLICATES = False   # diagnostic only unless investigation justifies it

# ----------------------------------------------------------------- modelling
TARGET = "trip_duration_minutes"
TIME_COL = "pickup_ts"
NUMERIC = ["trip_distance", "passenger_count"]
OUTLIER_IQR_MULTIPLIER = 1.5
# Only the duration target uses IQR fences. Trip distance is strongly
# right-skewed; passenger counts and surcharge fields are discrete/zero-heavy.
OUTLIER_COLUMNS = [TARGET]
CATEGORICAL = ["VendorID", "RatecodeID", "PULocationID", "DOLocationID",
               "pickup_hour", "pickup_dayofweek", "pickup_month", "is_weekend"]
DIAG_COLS = ["PU_Borough", "DO_Borough"]      # carried for diagnostics, never predictors
REQUIRED = [TIME_COL, TARGET] + NUMERIC + CATEGORICAL
TRAIN_FRAC, VALID_FRAC = 0.70, 0.15
SEED = 42
MAX_TRAIN_ROWS = int(os.environ.get("NYC_TAXI_MAX_TRAIN_ROWS", "1000000"))

GRIDS = {
    "LinearRegression": [
        {"regParam": 0.01, "elasticNetParam": 0.0},
        {"regParam": 0.10, "elasticNetParam": 0.0},
        {"regParam": 0.10, "elasticNetParam": 0.5},
    ],
    "DecisionTree": [
        {"maxDepth": 6, "minInstancesPerNode": 50},
        {"maxDepth": 8, "minInstancesPerNode": 100},
    ],
    "RandomForest": [
        {"numTrees": 50, "maxDepth": 8},
        {"numTrees": 100, "maxDepth": 10},
    ],
    "GBT": [
        {"maxIter": 30, "maxDepth": 3, "stepSize": 0.05},
        {"maxIter": 50, "maxDepth": 5, "stepSize": 0.05},
    ],
}
SELECTION_METRIC = "MAE"          # predeclared validation selection metric

# ----------------------------------------------------------------- Tableau exports
DURATION_BIN_MINUTES = 1.0
DISTANCE_BIN_MILES = 0.5
SHORT_TRIP_MAX_MIN = 10.0         # < 10 min  -> Short
LONG_TRIP_MIN_MIN = 30.0          # >= 30 min -> Long ; otherwise Medium
PRED_SAMPLE_PER_MODEL = 20000
RESIDUAL_CLIP_MIN = 60.0          # residual histogram clipped to +/- this many minutes


def ensure_dirs():
    for d in ALL_DIRS:
        Path(d).mkdir(parents=True, exist_ok=True)
