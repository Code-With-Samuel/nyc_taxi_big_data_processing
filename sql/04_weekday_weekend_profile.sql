-- Question: How do weekday patterns differ, and how do weekends compare? (CASE WHEN, DENSE_RANK)
WITH d AS (
  SELECT CASE pickup_dayofweek WHEN 2 THEN 'Monday' WHEN 3 THEN 'Tuesday' WHEN 4 THEN 'Wednesday'
           WHEN 5 THEN 'Thursday' WHEN 6 THEN 'Friday' WHEN 7 THEN 'Saturday' ELSE 'Sunday' END AS weekday_name,
         CASE WHEN pickup_dayofweek = 1 THEN 7 ELSE pickup_dayofweek - 1 END AS weekday_order,
         CASE WHEN is_weekend = 1 THEN 'Weekend' ELSE 'Weekday' END AS day_type,
         trip_duration_minutes
  FROM yellow_taxi
)
SELECT weekday_order, weekday_name, day_type, COUNT(*) AS trips,
       DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS volume_rank,
       AVG(trip_duration_minutes) AS mean_duration_min,
       percentile_approx(trip_duration_minutes, 0.5) AS median_duration_min
FROM d GROUP BY weekday_order, weekday_name, day_type ORDER BY weekday_order
