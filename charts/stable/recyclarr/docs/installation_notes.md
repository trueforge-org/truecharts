---
title: Installation Notes
---

Since Recyclarr 9, the container runs a persistent server that syncs on its own schedule. It no longer uses `CRON_SCHEDULE` and no longer creates config files on start. See the [upstream v9 upgrade guide](https://recyclarr.dev/guide/upgrade-guide/v9.0/).

## API key

The server needs an API key of at least 32 characters. Replace the placeholder in `recyclarr.apiKey` with your own key, for example from `openssl rand -hex 32`.

## Configuration

Put your files in the `/config` volume:

- `recyclarr.yml`, or files in `configs/`, for your Sonarr and Radarr instances.
- `settings.yml` for the sync schedule. Without it, Recyclarr syncs daily at midnight (time zone from `TZ`). Example:

```yaml
server:
  schedule:
    cron: "0 4 * * *"
  logging:
    format: text
```

The server reads `settings.yml` only at start, so restart the pod after you change it. Any error in a config file stops the server from starting. Check the pod logs if it does not become ready.

To run the CLI, use the running pod, for example `kubectl exec deploy/<release>-recyclarr -- recyclarr sync --preview`, or `recyclarr config create -t <template>` to create a config from a template.

:::tip

To edit recyclarr's files in the /config dir, I highly recommend using the codeserver Addon-on. It offers a web based file editor. Its meant to be temporarily so you can add/remove it any time.

:::
