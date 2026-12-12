-- Question: What share of trips are short, medium or long? (CASE WHEN; cut-offs: <10, 10-<30, >=30 minutes)
SELECT CASE WHEN trip_duration_minutes < 10 THEN '1) Short (<10 min)'
            WHEN trip_duration_minutes < 30 THEN '2) Medium (10 to <30 min)'
            ELSE '3) Long (30+ min)' END AS duration_category,
       COUNT(*) AS trips,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct,
       AVG(trip_distance) AS mean_distance_mi, AVG(trip_duration_minutes) AS mean_duration_min
FROM yellow_taxi
GROUP BY CASE WHEN trip_duration_minutes < 10 THEN '1) Short (<10 min)'
            WHEN trip_duration_minutes < 30 THEN '2) Medium (10 to <30 min)'
            ELSE '3) Long (30+ min)' END
ORDER BY duration_category
