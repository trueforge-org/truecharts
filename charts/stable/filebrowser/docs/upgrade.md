---
title: Upgrading to FileBrowser Quantum
---

Chart version 16.0.0 replaces the original FileBrowser application with FileBrowser Quantum v2.1.0. This is a breaking change: the app uses the new v2 configuration and a SQLite database instead of the old `filebrowser.json` and BoltDB database.

## Before upgrading

1. Back up the `config`, `database` and `data` volumes.
2. Set the chart Secret password in `secret.credentials.data.admin-password` instead of leaving `PLACEHOLDERPASSWORD`.
3. To import the old users, shares, API tokens and settings, add this temporary config override:

   ```yaml
   configmap:
     migration:
       enabled: true
       data:
         config.yaml: |
           http:
             port: 80
           server:
             cacheDir: /home/filebrowser/tmp
             database:
               path: /database/filebrowser.sqlite
               migrateFrom: /database/filebrowser.db
             sources:
               - path: /srv

   persistence:
     migration:
       enabled: true
       type: configmap
       objectName: migration
       mountPath: /home/filebrowser/data/config.yaml
       subPath: config.yaml
       readOnly: true
   ```

   Without this, FileBrowser Quantum creates a new empty database. The old `filebrowser.db` stays untouched, so you can still roll back to chart 15.x.

## After upgrading

1. Check the app logs for the migration result and confirm that your users, shares and API tokens are present.
2. Remove the temporary `configmap.migration` and `persistence.migration` override.
3. Keep a copy of the old `filebrowser.db` outside the active volume until you are sure the migration is complete.
4. Move extra mounts that were under `/data` to `/srv`.
5. The old `/config` volume is no longer part of the chart. Back up `filebrowser.json` if you still need it.
6. Custom `FB_*` environment variables from chart 15.x no longer apply.

If you use `hostPath` or NFS storage, make sure UID/GID 568 can write to the `data` and `database` volumes.

## Custom configuration and base URL

The baked config uses `/srv`, port 80 and base URL `/`. For extra sources, OIDC or a reverse-proxy subpath, mount your own `config.yaml` at `/home/filebrowser/data/config.yaml` and set `http.baseURL` and `http.trustProxyHeaders` there. See the [upstream configuration docs](https://filebrowserquantum.com/en/docs/getting-started/config/).
