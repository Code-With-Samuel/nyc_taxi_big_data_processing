#!/usr/bin/env bash
# Full pipeline (Linux/macOS). Run from the project root with the venv active.
# Review results/audit/profile_*.csv after step 04a. The interactive smoke-test
# notebook is run separately.
set -euo pipefail

run_notebook() {
  python -m nbconvert --to notebook --execute --inplace "scripts/$1.ipynb"
}

run_notebook 00_record_environment
run_notebook 00a_download_data        # skip if files are already in data/raw/yellow_taxi
run_notebook 02_inspect_months
run_notebook 02b_inspect_zone_lookup
run_notebook 03_combine_months
run_notebook 04a_profile_data
read -p "Check results/audit/profile_*.csv and the thresholds in config.py, then press Enter..."
run_notebook 04_clean_data_drop_nulls
run_notebook 05_zone_join_and_features
run_notebook 06_Spark_SQL_Taxi_Analysis
run_notebook 07_tableau_exports
run_notebook 08_train_models
run_notebook 09_model_diagnostics
run_notebook 10_tableau_model_exports
run_notebook 11_worksheet_reference
