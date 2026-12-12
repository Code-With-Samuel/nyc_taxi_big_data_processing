-- Question: Which are the top-5 drop-off zones in each borough? (DENSE_RANK, SUM OVER)
WITH zone_counts AS (
  SELECT DO_Borough, DOLocationID, DO_Zone, COUNT(*) AS trips
  FROM yellow_taxi GROUP BY DO_Borough, DOLocationID, DO_Zone
), ranked AS (
  SELECT *, DENSE_RANK() OVER (PARTITION BY DO_Borough ORDER BY trips DESC) AS borough_rank,
         SUM(trips) OVER (PARTITION BY DO_Borough) AS borough_total
  FROM zone_counts
)
SELECT DO_Borough, borough_rank, DOLocationID, DO_Zone, trips,
       ROUND(100.0 * trips / borough_total, 2) AS borough_share_pct
FROM ranked WHERE borough_rank <= 5 ORDER BY DO_Borough, borough_rank
