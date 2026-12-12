-- Question: Which are the top-5 pickup zones in each borough, and what share of borough pickups do they hold? (DENSE_RANK, SUM OVER)
WITH zone_counts AS (
  SELECT PU_Borough, PULocationID, PU_Zone, COUNT(*) AS trips, AVG(trip_duration_minutes) AS mean_duration_min
  FROM yellow_taxi GROUP BY PU_Borough, PULocationID, PU_Zone
), ranked AS (
  SELECT *, DENSE_RANK() OVER (PARTITION BY PU_Borough ORDER BY trips DESC) AS borough_rank,
         SUM(trips) OVER (PARTITION BY PU_Borough) AS borough_total
  FROM zone_counts
)
SELECT PU_Borough, borough_rank, PULocationID, PU_Zone, trips, mean_duration_min,
       ROUND(100.0 * trips / borough_total, 2) AS borough_share_pct
FROM ranked WHERE borough_rank <= 5 ORDER BY PU_Borough, borough_rank
