---
title: Installation notes
---

## Initial admin credentials

- **Username**: `admin`
- **Password**: read from the chart Secret `credentials`, key `admin-password`. The chart ships the visible placeholder `PLACEHOLDERPASSWORD`, so set a real password before installing.

FileBrowser Quantum reapplies `FILEBROWSER_ADMIN_PASSWORD` on every start. After the first start, either keep the Secret in sync with the password you use, or remove the `FILEBROWSER_ADMIN_PASSWORD` environment variable from the chart values so password changes made in the UI survive restarts.

## Custom configuration

The chart uses the image's baked `config.yaml`, which serves `/srv` on port 80. To add sources, change the port, enable OIDC, or run behind a reverse-proxy subpath, mount your own `config.yaml` at `/home/filebrowser/data/config.yaml`. See the [upstream configuration docs](https://filebrowserquantum.com/en/docs/getting-started/config/).
