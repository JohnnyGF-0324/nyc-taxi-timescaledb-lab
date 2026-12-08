-- Grafana Geomap, Heatmap layer. Use the PostGIS-enabled data source.
SELECT time_bucket('5 minutes', pickup_datetime) AS "time",
       trip_distance AS value,
       pickup_latitude AS latitude,
       pickup_longitude AS longitude
FROM public.rides
WHERE $__timeFilter(pickup_datetime)
  AND trip_distance > 5
  AND ST_Distance(
        pickup_geom,
        ST_Transform(ST_SetSRID(ST_MakePoint(-73.9851, 40.7589), 4326), 2163)
      ) < 2000
GROUP BY 1, 2, 3, 4
ORDER BY 1
LIMIT 500;
