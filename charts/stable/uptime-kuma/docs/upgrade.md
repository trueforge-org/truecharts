---
title: Upgrading to Uptime Kuma 2
---

Chart version 17.0.0 moves Uptime Kuma from 1.23 to 2.x and switches the default database from SQLite to MariaDB.
Uptime Kuma cannot migrate existing SQLite data into MariaDB, so an upgraded install starts with an empty database.

Back up the `config` volume (`/app/data`) before you upgrade. Uptime Kuma 2 removed the JSON backup and restore, so this volume is the only backup.

## Keep the existing SQLite data

To keep your monitors and history, stay on SQLite and disable the MariaDB dependency:

```yaml
dependencies:
  mariadb:
    enabled: false
workload:
  main:
    podSpec:
      containers:
        main:
          env:
            UPTIME_KUMA_DB_TYPE: sqlite
            UPTIME_KUMA_DB_HOSTNAME: ""
            UPTIME_KUMA_DB_PORT: ""
            UPTIME_KUMA_DB_NAME: ""
            UPTIME_KUMA_DB_USERNAME: ""
            UPTIME_KUMA_DB_PASSWORD: ""
          probes:
            startup:
              spec:
                # About 1 hour for the first start, which migrates the 1.x data
                failureThreshold: 720
```

On the first start, Uptime Kuma 2 migrates the 1.x heartbeat data. This can take from minutes to hours, depending on the number of monitors and the length of their history. The startup probe above gives it about an hour; raise `failureThreshold` further for a large history. Do not stop the pod while it runs. If the migration is interrupted, restore the backup and start again.

See the upstream [migration guide](https://github.com/louislam/uptime-kuma/wiki/Migration-From-v1-To-v2) for the other breaking changes in Uptime Kuma 2.
