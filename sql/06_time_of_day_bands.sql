-- Question: How do time-of-day / rush-hour bands differ in volume and speed? (CASE WHEN, date-time)
SELECT CASE WHEN is_weekend = 0 AND pickup_hour BETWEEN 6 AND 9 THEN '2) Weekday AM rush (06-09)'
            WHEN is_weekend = 0 AND pickup_hour BETWEEN 16 AND 19 THEN '4) Weekday PM rush (16-19)'
            WHEN pickup_hour BETWEEN 0 AND 5 THEN '1) Overnight (00-05)'
            WHEN pickup_hour BETWEEN 10 AND 15 THEN '3) Midday (10-15)'
            ELSE '5) Evening / other (20-23, weekend peaks)' END AS time_band,
       COUNT(*) AS trips,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct,
       AVG(trip_duration_minutes) AS mean_duration_min,
       percentile_approx(trip_duration_minutes, 0.5) AS median_duration_min,
       AVG(trip_distance / (trip_duration_minutes / 60.0)) AS mean_implied_speed_mph
FROM yellow_taxi
GROUP BY CASE WHEN is_weekend = 0 AND pickup_hour BETWEEN 6 AND 9 THEN '2) Weekday AM rush (06-09)'
            WHEN is_weekend = 0 AND pickup_hour BETWEEN 16 AND 19 THEN '4) Weekday PM rush (16-19)'
            WHEN pickup_hour BETWEEN 0 AND 5 THEN '1) Overnight (00-05)'
            WHEN pickup_hour BETWEEN 10 AND 15 THEN '3) Midday (10-15)'
            ELSE '5) Evening / other (20-23, weekend peaks)' END
ORDER BY time_band
