-- Question: What are the daily volume trends? (date_trunc, 7-day moving average, LAG day-over-day change)
WITH daily AS (
  SELECT CAST(date_trunc('day', pickup_ts) AS DATE) AS pickup_date, COUNT(*) AS trips,
         AVG(trip_duration_minutes) AS mean_duration_min
  FROM yellow_taxi GROUP BY CAST(date_trunc('day', pickup_ts) AS DATE)
)
SELECT pickup_date, trips,
       trips - LAG(trips) OVER (ORDER BY pickup_date) AS day_over_day_change,
       ROUND(AVG(trips) OVER (ORDER BY pickup_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 1) AS trips_7day_moving_avg,
       mean_duration_min,
       ROUND(AVG(mean_duration_min) OVER (ORDER BY pickup_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 3) AS duration_7day_moving_avg
FROM daily ORDER BY pickup_date
