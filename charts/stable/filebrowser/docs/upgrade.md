---
title: Upgrading to FileBrowser Quantum
---

Chart version 16.0.0 replaces the original FileBrowser application with FileBrowser Quantum v2.1.0 from the TrueForge container image. This is a breaking change: the app uses the v2 YAML configuration and a SQLite database instead of `filebrowser.json` and the BoltDB database.

## Before upgrading

1. Back up the `config`, `database` and `data` volumes.
2. Set the chart Secret password in `secret.credentials.data.admin-password` instead of leaving `PLACEHOLDERPASSWORD`.
3. To import the old users, shares, API tokens and settings, set `filebrowser.server.database.migrateFrom` to the legacy database path:

   ```yaml
   filebrowser:
     server:
       database:
         migrateFrom: /database/filebrowser.db
   ```

   Without this, FileBrowser Quantum creates a new empty database. The old `filebrowser.db` stays untouched, so you can still roll back to chart 15.x.

## After upgrading

1. Check the app logs for the migration result and confirm that your users, shares and API tokens are present.
2. Remove `filebrowser.server.database.migrateFrom` from your values and keep a copy of the old `filebrowser.db` outside the active volume until you are sure the migration is complete.
3. The old `/config` volume remains mounted at `/config`, but the chart now provides `/config/config.yaml` from `filebrowser` values. `filebrowser.json` is no longer used; back it up if you still need it.
4. Custom `FB_*` environment variables from chart 15.x no longer apply. Configure FileBrowser Quantum through `filebrowser` values instead (see the [installation notes](./installation-notes)).

### Verify migrated user scopes

The BoltDB migration does not import the classic user-level `scope` field. Users whose classic scope was not `/` can receive the source's default scope (`/` for `/data`), which may give them access to files outside their old scope. Before users rely on the upgraded instance, re-apply the scope for every affected user in FileBrowser Quantum's user settings and verify that they cannot list or read files outside it. Check every user whose classic scope was not `/`.

### Restore shares without a legacy source

Legacy share records without a `source` field migrate with an empty source, so their public links return `404 source not found`. Editing the share in the UI cannot fix the source. To keep the existing share links, scale the FileBrowser Deployment to zero, back up `/database/filebrowser.sqlite`, then update the migrated rows with a SQLite client and start the Deployment again:

```sh
sqlite3 /database/filebrowser.sqlite \
  "UPDATE shares SET source = '/data', share_settings = json_set(share_settings, '$.source', 'data') WHERE source = '';"
```

Use the path and name of your configured source if you changed `filebrowser.server.sources`. Alternatively, create new shares in the UI and update any published links; the old share hashes cannot be edited from the UI.

## Custom configuration and base URL

The default configuration uses `/data`, port `8080` and base URL `/`. Configure extra sources, OIDC, or a reverse-proxy subpath under `filebrowser` in values. If you change `filebrowser.http.port`, also set `service.main.ports.main.targetPort` to the same port. If you use a subpath, also set `http.trustProxyHeaders` and `http.trustedProxies` as described in the [upstream configuration docs](https://filebrowserquantum.com/en/docs/getting-started/config/).

## Upgrading from chart version 16.1.0

Chart version 16.1.0 shipped the original FileBrowser 2.63.23 by mistake. Version 16.1.1 returns to FileBrowser Quantum v2.1.0 and uses `/database/filebrowser.sqlite` again. Users and settings that you created in the app while running 16.1.0 are stored in `/config/filebrowser.db` and are not carried over. Files in the `data` volume are not affected.
