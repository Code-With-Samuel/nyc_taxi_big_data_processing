-- Question: What are the most common pickup-drop-off zone pairs within each pickup borough? (ROW_NUMBER, CTE)
WITH pairs AS (
  SELECT PU_Borough, PULocationID, PU_Zone, DOLocationID, DO_Zone, COUNT(*) AS trips,
         AVG(trip_duration_minutes) AS mean_duration_min, AVG(trip_distance) AS mean_distance_mi
  FROM yellow_taxi GROUP BY PU_Borough, PULocationID, PU_Zone, DOLocationID, DO_Zone
), ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY PU_Borough ORDER BY trips DESC) AS pair_rank,
         SUM(trips) OVER (PARTITION BY PU_Borough) AS borough_total
  FROM pairs
)
SELECT PU_Borough, pair_rank, PU_Zone, DO_Zone, trips, mean_duration_min, mean_distance_mi,
       ROUND(100.0 * trips / borough_total, 3) AS share_of_borough_pickups_pct
FROM ranked WHERE pair_rank <= 5 ORDER BY PU_Borough, pair_rank
