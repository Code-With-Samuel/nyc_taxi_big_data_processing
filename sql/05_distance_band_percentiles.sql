-- Question: How does duration vary with distance? (CASE WHEN bands, percentile_approx)
SELECT CASE WHEN trip_distance < 1 THEN '1) Under 1 mile'
            WHEN trip_distance < 3 THEN '2) 1 to under 3 miles'
            WHEN trip_distance < 5 THEN '3) 3 to under 5 miles'
            WHEN trip_distance < 10 THEN '4) 5 to under 10 miles'
            ELSE '5) 10 miles or more' END AS distance_band,
       COUNT(*) AS trips,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct,
       AVG(trip_duration_minutes) AS mean_duration_min,
       percentile_approx(trip_duration_minutes, array(0.25, 0.5, 0.75, 0.9)) AS duration_p25_p50_p75_p90
FROM yellow_taxi
GROUP BY CASE WHEN trip_distance < 1 THEN '1) Under 1 mile'
            WHEN trip_distance < 3 THEN '2) 1 to under 3 miles'
            WHEN trip_distance < 5 THEN '3) 3 to under 5 miles'
            WHEN trip_distance < 10 THEN '4) 5 to under 10 miles'
            ELSE '5) 10 miles or more' END
ORDER BY distance_band
