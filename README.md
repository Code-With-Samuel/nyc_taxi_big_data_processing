# NYC Yellow Taxi Big Data Processing

This project processes the 2025 NYC Yellow Taxi trip records with PySpark. It includes data acquisition and quality checks, feature engineering, Spark SQL analysis, duration-regression models, Tableau-ready exports, and Matplotlib diagnostics.

The analysis uses the official 2025 monthly Yellow Taxi Parquet files and the taxi-zone reference data. Project paths, data-quality thresholds, Spark settings, and model settings are centralized in [`config.py`](./config.py).

## What the project does

1. Downloads the 12 monthly trip files and taxi-zone reference files when they are not already present.
2. Checks monthly schemas and reference lookup quality, then combines the monthly inputs into a consistent dataset.
3. Profiles data-quality conditions before applying the ordered cleaning rules and calculating trip duration.
4. Joins pickup and drop-off taxi zones and creates calendar and model features.
5. Runs 17 Spark SQL analyses covering demand, trip duration, distance, time patterns, boroughs, and zones.
6. Exports aggregated CSV files for Tableau.
7. Splits eligible records chronologically into training, validation, and test partitions; trains and selects duration regressors using validation MAE; then evaluates the selected model on the held-out test partition.
8. Produces model diagnostics, additional Matplotlib visualizations, Tableau model exports, and worksheet reconciliation checks.

## Requirements

- Python 3.11 is the notebook environment used by this project.
- Java must be installed and available to PySpark.
- The package dependencies are listed in [`requirements.txt`](./requirements.txt), including PySpark 3.5.8, Matplotlib, and Jupyter Notebook.
- The full data pipeline uses local Spark. The default driver-memory setting is 8 GB; adjust it in your environment if your machine has different resources.

## Setup

Run commands from the repository root.

### Windows PowerShell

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

If PowerShell prevents virtual-environment activation, use the Python executable at `.venv\Scripts\python.exe` directly or follow your organization's PowerShell policy.

## Run the workflow

The pipeline scripts execute the main numbered notebooks in order and pause after profiling so you can review the quality report and thresholds before cleaning.

### Windows PowerShell

```powershell
.\run_all.ps1
```

### Linux or macOS

```bash
bash run_all.sh
```

The Spark smoke-test notebook (`scripts/01_spark_smoke_test.ipynb`) is intentionally not part of the batch pipeline. Run it separately when you want to inspect Spark's Jobs, Stages, and Executors UI; it pauses so you can capture screenshots.

You can also open individual notebooks in Jupyter and run their cells. Execute them from the repository environment and follow the numbered order. A downstream notebook requires the outputs of its upstream stages.

### Pipeline order

| Stage | Notebook | Purpose |
|---|---|---|
| Environment | `00_record_environment.ipynb` | Record runtime and machine details for reproducibility. |
| Download | `00a_download_data.ipynb` | Fetch missing 2025 monthly files and taxi-zone references. |
| Input checks | `02_inspect_months.ipynb`, `02b_inspect_zone_lookup.ipynb` | Review monthly schema/counts and taxi-zone lookup quality. |
| Combine | `03_combine_months.ipynb` | Standardize and union monthly records. |
| Profile | `04a_profile_data.ipynb` | Audit data-quality triggers and distributions before cleaning. |
| Clean and feature | `04_clean_data_drop_nulls.ipynb`, `05_zone_join_and_features.ipynb` | Apply quality rules, derive duration, join taxi zones, and create features. |
| Analysis and exports | `06_Spark_SQL_Taxi_Analysis.ipynb`, `07_tableau_exports.ipynb` | Run Spark SQL analyses and create Tableau CSVs. |
| Modeling | `08_train_models.ipynb` | Create chronological splits, fit candidate regressors, select by validation MAE, and evaluate on test data. |
| Diagnostics and reconciliation | `09_model_diagnostics.ipynb`, `10_tableau_model_exports.ipynb`, `11_worksheet_reference.ipynb` | Review test errors, export model results, and check worksheet totals. |

## Matplotlib visualizations

The existing [`09_model_diagnostics.ipynb`](./scripts/09_model_diagnostics.ipynb) notebook generates both the original model diagnostics and the additional visualizations. It runs after model training in the full workflow and can also be run on its own once the cleaned data, feature dataset, taxi-zone lookup, test predictions, selected-model metadata, and train/validation splits are available.

The additional PNG figures are saved under `results/figures/` in these subfolders:

- `01_model_diagnostics`: overall model comparison, actual-vs-predicted, residual, MAE, and feature-importance figures.
- `02_distributions`: histograms and empirical cumulative distribution plots.
- `03_comparative_analysis`: borough/vendor/payment comparisons and taxi-zone rankings.
- `04_temporal_analysis`: weekday/hour heatmaps, a daily calendar, and demand profiles.
- `05_relationship_analysis`: correlation, 3D, joint, and hexbin plots.
- `06_advanced_model_diagnostics`: selected-model residual plots and a learning curve.

The learning-curve stage refits the already selected model on increasing subsets of the training split and evaluates those fits against the existing validation split. Its maximum sample size is capped at 250,000 rows by default. Review `LEARNING_CURVE_MAX_ROWS` in the notebook before running it on a resource-constrained machine. These stages do not overwrite the cleaned data, feature data, saved models, or predictions. They write additional figures to dedicated subfolders and replace those generated PNG files if run again.

The sampled histograms include Gaussian KDE overlays. The plotting functions sample bounded subsets where collecting individual trip rows is needed; Spark-side aggregates are used for the temporal summaries, zone rankings, and payment mix.

## Data, configuration, and outputs

### Input data

By default, the download notebook stores data under:

- `data/raw/yellow_taxi/` — monthly trip Parquet files.
- `data/reference/` — taxi-zone lookup and boundary files.

The notebook preserves existing destination files rather than replacing them. If you have supplied source files already, put them in the configured locations before running the relevant notebook.

### Main generated data and reports

- `data/interim/yellow_taxi_2025_union/` — standardized union of monthly inputs.
- `data/processed/yellow_taxi_2025_cleaned/` — records retained by the cleaning stage, with the derived duration target.
- `data/processed/modelling_features/` — zone-enriched features for analysis and modeling.
- `data/processed/model_split_70_15_15/` — chronological training, validation, and test partitions.
- `results/audit/` — environment, input, data-quality, and worksheet reconciliation records.
- `results/metrics/` and `results/predictions/` — model metrics, selected-model information, and test predictions.
- `results/figures/` — existing model diagnostics and the additional Matplotlib figures.
- `data/local_exports/` — compact CSV exports for Tableau.
- `models/` — fitted model artifacts.

These are generated outputs; rerun the appropriate preceding notebook if a required output is missing.

### Configuration

Change project constants in `config.py` rather than editing paths or thresholds in individual notebooks. Supported environment overrides include:

- `NYC_TAXI_RAW_DIR` and `NYC_TAXI_EXPECTED_FILES` for raw-data location and expected monthly file count.
- `SPARK_DRIVER_MEMORY`, `SPARK_SHUFFLE_PARTITIONS`, and `SPARK_LOCAL_DIR` for local Spark resources.
- `NYC_TAXI_MAX_TRAIN_ROWS` for the maximum training sample used during model fitting.

The project uses UTC as Spark's session timezone so timezone-naive pickup timestamps are treated as the recorded NYC wall-clock values for the calendar features and trip durations.

## Project layout

```text
.
├── assignment_requirements/   # Local assignment/reference documents
├── common.py                  # Shared Spark and CSV helpers
├── config.py                  # Paths, thresholds, Spark, and model settings
├── data/                      # Raw and generated datasets
├── models/                    # Trained model artifacts
├── reports/                   # Report outputs
├── requirements.txt
├── results/                   # Audits, metrics, predictions, and figures
├── run_all.ps1                # Windows batch workflow
├── run_all.sh                 # Linux/macOS batch workflow
├── scripts/                   # Numbered Jupyter workflow, including diagnostics and visualizations
├── sql/                       # SQL analysis reference queries
├── tableau/                   # Tableau-related project resources
└── screenshots/               # Captured Spark UI screenshots
```

## Troubleshooting

- **A required output is missing:** run the earlier stage named in the error message, then retry the downstream notebook or script.
- **Monthly input count does not match:** check that all expected 2025 monthly Parquet files are in the configured raw-data directory.
- **Spark cannot find Java or fails to start:** install a Java runtime supported by your PySpark version and verify that it is available in the active terminal.
- **Spark runs out of memory or is too slow:** reduce the training or visualization sample caps where appropriate, or adjust the Spark resource settings in `config.py` and environment variables for your machine.
- **No figures are produced:** check the diagnostics notebook's prerequisite paths and the required columns in the saved Parquet/prediction data; run the associated upstream stages first.

