# Full pipeline (Windows PowerShell). Run from the project root with the venv active.
# 01_spark_smoke_test.ipynb is interactive (screenshots) and is run separately.
$ErrorActionPreference = "Stop"

function Invoke-Notebook($name) {
    python -m nbconvert --to notebook --execute --inplace "scripts/$name.ipynb"
    if ($LASTEXITCODE -ne 0) { throw "$name failed" }
}

$steps = @("00_record_environment","00a_download_data","02_inspect_months","02b_inspect_zone_lookup",
           "03_combine_months","04a_profile_data")
foreach ($s in $steps) { Invoke-Notebook $s }
Read-Host "Check results/audit/profile_*.csv and thresholds in config.py, then press Enter"
$steps2 = @("04_clean_data_drop_nulls","05_zone_join_and_features","06_Spark_SQL_Taxi_Analysis",
            "07_tableau_exports","08_train_models","09_model_diagnostics",
            "10_tableau_model_exports","11_worksheet_reference")
foreach ($s in $steps2) { Invoke-Notebook $s }
