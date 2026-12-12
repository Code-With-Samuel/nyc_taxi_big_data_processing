-- Question: Within each weekday, how does volume change from one hour to the next? (LEAD, RANK, weekday x hour profile)
WITH wh AS (
  SELECT CASE WHEN pickup_dayofweek = 1 THEN 7 ELSE pickup_dayofweek - 1 END AS weekday_order,
         pickup_hour, COUNT(*) AS trips, AVG(trip_duration_minutes) AS mean_duration_min
  FROM yellow_taxi GROUP BY CASE WHEN pickup_dayofweek = 1 THEN 7 ELSE pickup_dayofweek - 1 END, pickup_hour
)
SELECT weekday_order, pickup_hour, trips, mean_duration_min,
       LEAD(trips) OVER (PARTITION BY weekday_order ORDER BY pickup_hour) - trips AS change_to_next_hour,
       RANK() OVER (PARTITION BY weekday_order ORDER BY trips DESC) AS hour_rank_within_weekday
FROM wh ORDER BY weekday_order, pickup_hour
