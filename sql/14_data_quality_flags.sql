-- Question: How prevalent are questionable values in the cleaned data? (CASE WHEN quality flags)
WITH f AS (
  SELECT CASE WHEN passenger_count IS NULL THEN 'passenger_count missing'
              WHEN passenger_count = 0 THEN 'passenger_count = 0'
              WHEN passenger_count > 6 THEN 'passenger_count > 6'
              ELSE 'passenger_count 1-6' END AS passenger_flag,
         CASE WHEN trip_distance / (trip_duration_minutes / 60.0) > 80 THEN 'implied speed > 80 mph'
              WHEN trip_distance / (trip_duration_minutes / 60.0) < 2 THEN 'implied speed < 2 mph'
              ELSE 'implied speed 2-80 mph' END AS speed_flag,
         CASE WHEN PU_Zone IS NULL OR DO_Zone IS NULL THEN 'unmatched zone' ELSE 'zones matched' END AS zone_flag,
         CASE WHEN PU_Borough IN ('Unknown', 'N/A') OR DO_Borough IN ('Unknown', 'N/A') THEN 'unknown borough' ELSE 'known borough' END AS borough_flag
  FROM yellow_taxi
)
SELECT 'passenger' AS check_group, passenger_flag AS flag, COUNT(*) AS trips, ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 3) AS share_pct FROM f GROUP BY passenger_flag
UNION ALL
SELECT 'speed', speed_flag, COUNT(*), ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 3) FROM f GROUP BY speed_flag
UNION ALL
SELECT 'zone', zone_flag, COUNT(*), ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 3) FROM f GROUP BY zone_flag
UNION ALL
SELECT 'borough', borough_flag, COUNT(*), ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 3) FROM f GROUP BY borough_flag
ORDER BY check_group, flag
