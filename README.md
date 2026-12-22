# NYC Yellow Taxi Big Data Processing

An end-to-end 2025 NYC Yellow Taxi analytics project built with **PySpark, MLlib, Spark SQL, Matplotlib, and Tableau**.

The pipeline:

- Downloads and validates official monthly taxi records.
- Cleans trip data and joins taxi-zone information.
- Runs 17 Spark SQL analyses.
- Builds Tableau-ready exports.
- Evaluates a mean-prediction benchmark and fits an untuned, default Linear Regression baseline before comparing both with tuned trip-duration models.
- Produces model diagnostics, visualizations, and worksheet reconciliation checks.

## Project Screenshots

### Tableau dashboard

![NYC Yellow Taxi Tableau Dashboard](./screenshots/tableau_dashboard/Screenshot%202026-12-19%20131949.png)

### Spark UI

![Spark UI Screenshot](./screenshots/spark_screenshots/Screenshot%202026-12-20%20090414.png)

### Tableau worksheet

![Tableau Worksheet Screenshot](./screenshots/tableau_worksheets/Screenshot%202026-12-19%20133417.png)

### Model analysis

<table>
  <tr>
    <td><img src="./results/figures/01_model_diagnostics/01_test_error_by_model.png" alt="Test error by model" width="420"></td>
    <td><img src="./results/figures/01_model_diagnostics/02_actual_vs_predicted.png" alt="Actual vs predicted" width="420"></td>
  </tr>
  <tr>
    <td><img src="./results/figures/06_advanced_model_diagnostics/33_learning_curve_best_model.png" alt="Learning curve" width="420"></td>
    <td><img src="./results/figures/04_temporal_analysis/18_hour_vs_weekday_trip_count_heatmap.png" alt="Pickup volume heatmap" width="420"></td>
  </tr>
</table>

## Technology Stack

- **Python 3.11**
- **PySpark 3.5.8** for local distributed processing
- **Spark SQL** for trip analysis
- **PySpark MLlib** for duration prediction
- **Matplotlib** for diagnostic and exploratory figures
- **Tableau** for interactive dashboards and worksheets
- **Jupyter Notebook** for the numbered workflow

## Pipeline Overview

| Stage | Notebook | Main output |
|---|---|---|
| Environment | `00_record_environment.ipynb` | Runtime audit |
| Download | `00a_download_data.ipynb` | Monthly and reference data |
| Input checks | `02_inspect_months.ipynb`, `02b_inspect_zone_lookup.ipynb` | Schema and lookup audits |
| Combine | `03_combine_months.ipynb` | Standardized monthly union |
| Profile | `04a_profile_data.ipynb` | Pre-cleaning quality profile |
| Clean | `04_clean_data_drop_nulls.ipynb` | Retained trips and cleaning audit |
| Features | `05_zone_join_and_features.ipynb` | Zone and calendar features |
| Spark SQL | `06_Spark_SQL_Taxi_Analysis.ipynb` | 17 analytical queries |
| Tableau exports | `07_tableau_exports.ipynb` | Worksheet CSV extracts |
| Modeling | `08_train_models.ipynb` | 70/15/15 split, mean benchmark, default Linear Regression baseline, and tuned models |
| Diagnostics | `09_model_diagnostics.ipynb` | Held-out test comparison of both baselines and tuned models, plus analysis figures |
| Model exports | `10_tableau_model_exports.ipynb` | Tableau metric, prediction, and residual exports for both baselines and tuned models |
| Reconciliation | `11_worksheet_reference.ipynb` | Worksheet total checks |

The interactive Spark UI check is in `scripts/01_spark_smoke_test.ipynb`. It is not included in the automated batch workflow.

## Setup

Run commands from the repository root.

### Windows

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

### Linux or macOS

```bash
python3.11 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Java must be installed and available to PySpark.

## Run the Workflow

### Windows

```powershell
.\run_all.ps1
```

### Linux or macOS

```bash
bash run_all.sh
```

The batch scripts stop for review after the profiling stage. Run individual notebooks in numbered order when troubleshooting or reviewing a specific stage.

## Key Outputs

- `data/raw/yellow_taxi/` - official monthly trip Parquet files
- `data/reference/` - taxi-zone lookup and boundary data
- `data/interim/yellow_taxi_2025_union/` - standardized union
- `data/processed/yellow_taxi_2025_cleaned/` - cleaned trips
- `data/processed/modelling_features/` - zone and calendar features
- `data/processed/model_split_70_15_15/` - chronological train, validation, and test splits
- `data/local_exports/` - Tableau CSV exports
- `models/` - fitted MLlib model artifacts, including the default `LinearRegressionBase`
- `results/metrics/` - metrics for the mean benchmark, default Linear Regression baseline, and tuned models
- `results/predictions/` - test predictions
- `results/figures/` - exploratory and model-diagnostic PNG files
- `results/audit/` - environment, quality, download, and reconciliation reports
- `tableau/` - Tableau workbook and dashboard resources
- `screenshots/` - Spark and Tableau evidence

## Project Configuration

[`config.py`](./config.py) centralizes project paths, cleaning thresholds, Spark resources, and modelling settings.

Important environment overrides:

- `NYC_TAXI_RAW_DIR` - raw-data location
- `NYC_TAXI_EXPECTED_FILES` - expected monthly file count
- `SPARK_DRIVER_MEMORY` - local Spark driver memory
- `SPARK_SHUFFLE_PARTITIONS` - Spark shuffle partition count
- `SPARK_LOCAL_DIR` - Spark temporary directory
- `NYC_TAXI_MAX_TRAIN_ROWS` - maximum model-training sample

## Reproducibility Notes

- Data is split chronologically: 70% train, 15% validation, 15% test.
- `MeanBaseline` predicts the training-set average duration and is retained as a simple benchmark.
- `LinearRegressionBase` uses the default MLlib Linear Regression estimator on the actual prepared features and bounded training sample; it is evaluated separately from the tuned `LinearRegression`.
- Validation MAE selects the best hyperparameters for each tuned model and the overall model used for downstream diagnostics.
- The held-out test partition is evaluated once after selection.
- Spark uses UTC while processing the source timestamps as recorded NYC wall-clock values.
- Generated outputs should be recreated from the corresponding upstream notebook when missing.

## Troubleshooting

- **Missing Java:** install Java and confirm it is available in the active terminal.
- **Missing outputs:** run the required earlier numbered notebook first.
- **Monthly file mismatch:** confirm all 12 2025 monthly Parquet files are in `data/raw/yellow_taxi/`.
- **Low memory:** reduce `NYC_TAXI_MAX_TRAIN_ROWS` or increase available Spark memory.
- **No figures:** verify upstream cleaned data, feature data, predictions, and model metadata exist.

