-- Question: How do weekly volumes accumulate across the year? (date_trunc week, running total, LEAD)
WITH weekly AS (
  SELECT CAST(date_trunc('week', pickup_ts) AS DATE) AS week_start, COUNT(*) AS trips
  FROM yellow_taxi GROUP BY CAST(date_trunc('week', pickup_ts) AS DATE)
)
SELECT week_start, trips,
       SUM(trips) OVER (ORDER BY week_start) AS running_total_trips,
       ROUND(100.0 * SUM(trips) OVER (ORDER BY week_start) / SUM(trips) OVER (), 2) AS cumulative_share_pct,
       LEAD(trips) OVER (ORDER BY week_start) AS next_week_trips,
       LEAD(trips) OVER (ORDER BY week_start) - trips AS change_to_next_week
FROM weekly ORDER BY week_start
