---
title: ESPHome Installation Notes
---

## Storage and Cache Paths

The chart mounts three persistent volumes: `/config` for device YAML configurations, `/cache` for PlatformIO and ESP-IDF toolchains, and `/build` for compiled build artefacts.

By default, the chart sets:

- `HOME=/cache` (keeps ESP-IDF toolchain caches under `$HOME/.cache/esphome/idf` off `/config`)
- `PLATFORMIO_CORE_DIR=/cache/platformio`
- `ESPHOME_DATA_DIR=/cache`
- `ESPHOME_BUILD_PATH=/build`

### Upgrading from chart versions before `28.0.0`

Starting with `28.0.0`, `HOME` moved from `/config` to `/cache` and `ESPHOME_DATA_DIR` is set to `/cache`. Device YAML configs remain in `/config`, while any toolchain caches previously downloaded into `/config/.cache` will be re-downloaded into `/cache` (you can remove `/config/.cache` manually to reclaim space). If you are upgrading from chart `<= 25.9.4` (`appVersion <= 2026.6.5`) and have an `ignored-devices.json` in `/cache/data/` (or in `/config/.esphome/` if `ESPHOME_DATA_DIR` was manually unset), copy it to `/cache/ignored-devices.json` so the dashboard keeps your ignored-devices list.

## Preventing Compile OOM Kills

- **Disk-backed `/tmp`:** `persistence.tmp.medium` is set to `""` so temporary compiler files (`TMPDIR=/tmp` by default) do not consume pod RAM (`tmpfs`). If your `/tmp` mount is small and `gcc`/`cc1plus` intermediate files fill it, you can override `TMPDIR: /build` under `workload.main.podSpec.containers.main.env`.
- **Capping parallel ESP-IDF jobs:** `idf.py`/`ninja` detects the node's CPU count rather than the pod's `resources.limits.cpu`. On many-core nodes, this can spawn more parallel compiler/linker processes than the pod's memory limit can hold. Set `IDF_PY_BUILD_JOBS` (and/or increase `resources.limits.memory` to `4Gi+`) if ESP-IDF builds get OOM-killed:

```yaml
workload:
  main:
    podSpec:
      containers:
        main:
          env:
            IDF_PY_BUILD_JOBS: 2
```
