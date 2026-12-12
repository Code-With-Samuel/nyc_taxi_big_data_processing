-- Question: How does trip volume and mean/median duration change month to month? (LAG, window)
WITH monthly AS (
  SELECT pickup_month, COUNT(*) AS trips,
         AVG(trip_duration_minutes) AS mean_duration_min,
         percentile_approx(trip_duration_minutes, 0.5) AS median_duration_min
  FROM yellow_taxi GROUP BY pickup_month
)
SELECT pickup_month, trips,
       LAG(trips) OVER (ORDER BY pickup_month) AS previous_month_trips,
       trips - LAG(trips) OVER (ORDER BY pickup_month) AS change_from_previous,
       ROUND(100.0 * (trips - LAG(trips) OVER (ORDER BY pickup_month))
             / LAG(trips) OVER (ORDER BY pickup_month), 2) AS pct_change,
       ROUND(100.0 * trips / SUM(trips) OVER (), 2) AS pct_of_year,
       SUM(trips) OVER (ORDER BY pickup_month) AS running_total_trips,
       mean_duration_min, median_duration_min,
       mean_duration_min - LAG(mean_duration_min) OVER (ORDER BY pickup_month) AS mean_duration_change
FROM monthly ORDER BY pickup_month
