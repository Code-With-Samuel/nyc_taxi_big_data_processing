-- Question: Which pickup hours are busiest, and how concentrated is activity? (RANK, SUM OVER, running share)
WITH hourly AS (
  SELECT pickup_hour, COUNT(*) AS trips, AVG(trip_duration_minutes) AS mean_duration_min,
         percentile_approx(trip_duration_minutes, 0.5) AS median_duration_min
  FROM yellow_taxi GROUP BY pickup_hour
)
SELECT pickup_hour, trips,
       RANK() OVER (ORDER BY trips DESC) AS volume_rank,
       ROUND(100.0 * trips / SUM(trips) OVER (), 2) AS share_pct,
       ROUND(100.0 * SUM(trips) OVER (ORDER BY pickup_hour) / SUM(trips) OVER (), 2) AS cumulative_share_pct,
       mean_duration_min, median_duration_min
FROM hourly ORDER BY pickup_hour
