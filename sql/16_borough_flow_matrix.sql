-- Question: Where do trips from each pickup borough end? (borough-to-borough flows, share within origin via SUM OVER)
SELECT PU_Borough, DO_Borough, COUNT(*) AS trips,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY PU_Borough), 2) AS share_of_pickup_borough_pct,
       AVG(trip_duration_minutes) AS mean_duration_min, AVG(trip_distance) AS mean_distance_mi
FROM yellow_taxi GROUP BY PU_Borough, DO_Borough
ORDER BY PU_Borough, trips DESC
