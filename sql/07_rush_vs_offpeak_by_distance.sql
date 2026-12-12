-- Question: For comparable distances, are weekday rush-hour trips slower than off-peak? (CTE, CASE WHEN, percentile_approx)
WITH labelled AS (
  SELECT CASE WHEN is_weekend = 0 AND (pickup_hour BETWEEN 7 AND 9 OR pickup_hour BETWEEN 16 AND 19)
              THEN 'Rush hour' ELSE 'Off-peak' END AS period,
         CASE WHEN trip_distance < 1 THEN '1) <1 mi' WHEN trip_distance < 3 THEN '2) 1-3 mi'
              WHEN trip_distance < 5 THEN '3) 3-5 mi' WHEN trip_distance < 10 THEN '4) 5-10 mi'
              ELSE '5) 10+ mi' END AS distance_band,
         trip_duration_minutes, trip_distance
  FROM yellow_taxi
), agg AS (
  SELECT distance_band, period, COUNT(*) AS trips, AVG(trip_duration_minutes) AS mean_duration_min,
         percentile_approx(trip_duration_minutes, 0.5) AS median_duration_min
  FROM labelled GROUP BY distance_band, period
)
SELECT distance_band, period, trips, mean_duration_min, median_duration_min,
       mean_duration_min - AVG(mean_duration_min) OVER (PARTITION BY distance_band) AS diff_from_band_average_min
FROM agg ORDER BY distance_band, period
