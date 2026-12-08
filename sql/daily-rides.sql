-- Grafana PostgreSQL data source, Time series format. Select dates in January 2016.
SELECT time_bucket('1 day', pickup_datetime) AS "time",
       count(*) AS rides
FROM public.rides
WHERE $__timeFilter(pickup_datetime)
GROUP BY 1
ORDER BY 1;
