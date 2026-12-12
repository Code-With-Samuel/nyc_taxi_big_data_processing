-- Question: What does the duration distribution look like overall and in each month? (percentile_approx)
SELECT CAST(pickup_month AS STRING) AS pickup_month, COUNT(*) AS trips,
       percentile_approx(trip_duration_minutes, array(0.05, 0.25, 0.5, 0.75, 0.9, 0.95, 0.99)) AS duration_percentiles_min,
       AVG(trip_duration_minutes) AS mean_min, STDDEV(trip_duration_minutes) AS stddev_min
FROM yellow_taxi GROUP BY pickup_month
UNION ALL
SELECT 'ALL', COUNT(*),
       percentile_approx(trip_duration_minutes, array(0.05, 0.25, 0.5, 0.75, 0.9, 0.95, 0.99)),
       AVG(trip_duration_minutes), STDDEV(trip_duration_minutes)
FROM yellow_taxi
ORDER BY pickup_month
