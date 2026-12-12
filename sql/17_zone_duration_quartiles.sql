-- Question: Which busy pickup zones have unusually long or short average trips? (CTE, HAVING, NTILE, RANK; zones with >= 1000 trips)
WITH z AS (
  SELECT PULocationID, PU_Zone, PU_Borough, COUNT(*) AS trips, AVG(trip_duration_minutes) AS mean_duration_min,
         percentile_approx(trip_duration_minutes, 0.5) AS median_duration_min, AVG(trip_distance) AS mean_distance_mi
  FROM yellow_taxi GROUP BY PULocationID, PU_Zone, PU_Borough HAVING COUNT(*) >= 1000
)
SELECT PULocationID, PU_Zone, PU_Borough, trips, mean_duration_min, median_duration_min, mean_distance_mi,
       NTILE(4) OVER (ORDER BY mean_duration_min) AS duration_quartile,
       RANK() OVER (ORDER BY mean_duration_min DESC) AS longest_duration_rank
FROM z ORDER BY mean_duration_min DESC
