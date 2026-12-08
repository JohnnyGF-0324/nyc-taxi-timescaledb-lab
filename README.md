# NYC taxi rides with TimescaleDB, PostGIS and Grafana

A local TimescaleDB and PostGIS lab exploring 10.9 million NYC taxi rides, database restore verification, and Grafana dashboards.

I imported **10,906,860 rides** into a TimescaleDB hypertable on my Windows ThinkPad. When the mapping exercise needed PostGIS, I restored the database into a second Docker container, checked the ride count, and connected Grafana to the restored copy.

## Explore the dashboards

| Dashboard | What it shows | Panel query |
| --- | --- | --- |
| NYC Taxi Rides | Daily pickup counts for the selected dates in January 2016 | [Daily rides](sql/daily-rides.sql) |
| NYC Taxi Pickup Heatmap | Pickup locations within 2 km of Times Square for trips over 5 miles | [Pickup heatmap](sql/pickup-heatmap.sql) |

The heatmap query returns up to 500 grouped points in time order. It shows where qualifying pickups cluster within those results. The daily panel counts every matching ride.

## Import the saved Grafana dashboards

Download [NYC Taxi Rides](dashboards/daily-rides.json) and [NYC Taxi Pickup Heatmap](dashboards/pickup-heatmap.json) using GitHub’s **Download raw file** button. These are Grafana dashboard schema v2 exports. In a compatible Grafana instance, open **Dashboards → New → Import**, upload one JSON file at a time, and select the corresponding PostgreSQL data source. Use the PostGIS-enabled database for the heatmap. If Grafana prompts for a data source in the panel editor, select it there and save. Choose a January 2016 time window to view the imported rides.

## A dashboard that ignored its time picker

Changing the dates in Grafana initially left the heatmap unchanged. The SQL had a fixed six-hour window on January 1, 2016. I replaced that condition with Grafana’s `$__timeFilter(pickup_datetime)` and kept the distance filters. To verify the fix, I switched from January 1–2 to January 15–16 and checked that the timestamps in Table view moved into the second window.

## Follow the lab

1. Use the official transport tutorial to create the `rides` hypertable and lookup tables, then import the public NYC taxi CSV. The lab used PostgreSQL 17, TimescaleDB 2.32.2 and Docker Desktop. [Dataset and schema instructions](https://www.tigerdata.com/docs/learn/tutorials/analyze-transport-data)
2. Follow the [restore walkthrough](docs/restore.md) for the PostGIS migration, row-count check and geometry setup.
3. Put Grafana and the database containers on the same Docker network. Configure PostgreSQL data sources with database `monitor_lab` and the read-only `grafana_reader` login. In this lab the daily panel used `joao-timescale-lab:5432` and the heatmap used `joao-timescale-restore:5432`.
4. Paste each panel query into Grafana’s PostgreSQL **Code** editor. Use **Time series** format, choose January 2016 dates, and choose the **Geomap → Heatmap** layer for the pickup panel. Both queries use Grafana’s time-filter macro.

The project files document the lab. Database dumps and credentials stay local.
