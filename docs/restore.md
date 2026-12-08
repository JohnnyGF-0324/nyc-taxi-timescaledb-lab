# Restoring the taxi database for PostGIS

The original PostgreSQL 17 container ran TimescaleDB 2.32.2. This check returned zero rows there. The second image, `timescale/timescaledb-ha:pg17.12-ts2.32.2`, offered PostGIS 3.7.0 and had the same TimescaleDB version enabled in its new `monitor_lab` database.

```sql
SELECT name, default_version, installed_version
FROM pg_available_extensions
WHERE name IN ('timescaledb', 'postgis')
ORDER BY name;
```

## Backup and restore

These PowerShell commands assume the two lab containers are running, each with a separate data volume. The target starts with a fresh `monitor_lab` database and TimescaleDB enabled. Set the two variables to your container names and use the same PowerShell session throughout. Run each command separately and check its result before continuing.

```powershell
$SourceContainer = 'joao-timescale-lab'
$RestoreContainer = 'joao-timescale-restore'

docker exec $SourceContainer pg_dump -U postgres -d monitor_lab -Fc -f /tmp/monitor_lab.dump
docker cp "${SourceContainer}:/tmp/monitor_lab.dump" ./monitor_lab.dump
docker cp ./monitor_lab.dump "${RestoreContainer}:/tmp/monitor_lab.dump"
docker exec $RestoreContainer psql -U postgres -d monitor_lab -c "CREATE ROLE grafana_reader LOGIN;"
docker exec $RestoreContainer psql -U postgres -d monitor_lab -c "SELECT timescaledb_pre_restore();"
docker exec $RestoreContainer pg_restore -U postgres -d monitor_lab --exit-on-error --verbose /tmp/monitor_lab.dump
```

Immediately after `pg_restore`, check `$LASTEXITCODE`. The lab returned 0. Complete the restore on the target and verify its ride count:

```powershell
docker exec $RestoreContainer psql -U postgres -d monitor_lab -c "SELECT timescaledb_post_restore();"
docker exec $RestoreContainer psql -U postgres -d monitor_lab -c "SELECT count(*) FROM public.rides;"
```

The count matched the original import of **10,906,860**. This verifies the table total. The dump included table grants, and creating the cluster-level login before restoring allowed PostgreSQL to apply the grant on `rides`. Set the login password interactively with `\password grafana_reader` in the target database.

## Prepare the coordinates

In the restored database, enable PostGIS and populate both point columns. These are one-time setup statements. The update rewrites the full dataset.

```sql
CREATE EXTENSION postgis;
ALTER TABLE public.rides ADD COLUMN pickup_geom geometry(Point, 2163);
ALTER TABLE public.rides ADD COLUMN dropoff_geom geometry(Point, 2163);

UPDATE public.rides
SET pickup_geom = ST_Transform(ST_SetSRID(ST_MakePoint(pickup_longitude, pickup_latitude), 4326), 2163),
    dropoff_geom = ST_Transform(ST_SetSRID(ST_MakePoint(dropoff_longitude, dropoff_latitude), 4326), 2163);
```

In this lab the update initially hit the TimescaleDB tuple decompression limit. For the retry in the restored lab, the tutorial's session setting was applied with `SET timescaledb.max_tuples_decompressed_per_dml_transaction TO 0;`. Running the update again in that session returned `UPDATE 10906860`. Zero removes the per-transaction limit for that session.

[TimescaleDB logical backup and restore](https://www.tigerdata.com/docs/deploy/self-hosted/backup-and-restore/logical-backup) · [Tiger Data transport tutorial](https://www.tigerdata.com/docs/learn/tutorials/analyze-transport-data)
