---
title: Installation notes
---

## Initial admin credentials

- **Username**: `admin`
- **Password**: read from the chart Secret `credentials`, key `admin-password`. The chart ships the visible placeholder `PLACEHOLDERPASSWORD`, so set a real password before installing.

FileBrowser Quantum reapplies `FILEBROWSER_ADMIN_PASSWORD` on every start. After the first start, either keep the Secret in sync with the password you use, or remove the `FILEBROWSER_ADMIN_PASSWORD` environment variable from the chart values so password changes made in the UI survive restarts.

## Configuration

The chart renders `filebrowser` values to a Secret and mounts it as `/config/config.yaml`. The default configuration serves the `data` volume at `/data` on port `8080`, with the SQLite database at `/database/filebrowser.sqlite` and the preview cache at `/tmp/filebrowser`.

See the [upstream configuration docs](https://filebrowserquantum.com/en/docs/getting-started/config/) for all options. For example, to add a source or run behind a reverse-proxy subpath:

```yaml
filebrowser:
  http:
    baseURL: /filebrowser
    trustProxyHeaders: true
    trustedProxies:
      - 10.0.0.0/8
  server:
    sources:
      - path: /data
        config:
          defaultEnabled: true
      - path: /media
        config:
          defaultEnabled: true
```

Mount extra volumes under `persistence` at the paths used in `filebrowser.server.sources`. If you change `filebrowser.http.port`, also set `service.main.ports.main.targetPort` to the same port so the Service reaches the app.

The old `/config` volume is still mounted at `/config`, but the chart-managed `/config/config.yaml` replaces it. The old `filebrowser.json` is not used by FileBrowser Quantum. The old `/database` volume keeps its mount path, now holding `filebrowser.sqlite` next to the legacy `filebrowser.db`.
