---
title: Upgrading to chart 21.0.0
---

:::danger

Chart version 21.0.0 moves OctoPrint to the TrueForge `oci.trueforge.org/containerforge/octoprint` image, which runs Python 3.15 instead of Python 3.10. Your settings, users, uploaded files and timelapses carry over, but plugins installed through the Plugin Manager must be reinstalled.

:::

The old Docker Hub image (`octoprint/octoprint`) no longer receives updates. Python 3.10 has reached end of life, and OctoPrint shows a warning about it roughly every 30 days.

See the upstream [Upgrading to the Python 3.13 images](https://github.com/OctoPrint/octoprint-docker#upgrading-to-the-python-313-images) guide for the full explanation. The plugin reinstall is the same, but this image needs the command-line steps below.

## Before upgrading

1. In OctoPrint, open **Settings » Backup & Restore**, create a backup and download it.
2. Open **Settings » Plugin Manager** and click **Export**. Keep `plugin_list.json` as a reference for which plugins to reinstall. For plugins from the plugin repository, it also contains the archive URLs.
3. Keep both files somewhere safe until the upgrade is finished.

## After upgrading

The image's virtualenv rejects the Plugin Manager's built-in install button. Reinstall plugins from the command line instead.

1. Install each plugin from PyPI or from its archive URL. Replace the namespace, deployment name and plugin with your values:

   ```shell
   kubectl exec -n <namespace> deploy/octoprint -- \
     env PIP_USER=false /app/venv/bin/pip install --upgrade \
     --target /config/plugins <plugin-package-or-archive>
   ```

2. Restart OctoPrint, for example with `kubectl rollout restart -n <namespace> deploy/octoprint` or from the web interface.
3. Check that the plugins appear and work under **Settings » Plugin Manager**.
4. Optional: remove the old Python 3.10 plugin packages to free up space:

   ```shell
   kubectl exec -n <namespace> deploy/octoprint -- \
     rm -rf /config/plugins/lib/python3.10
   ```

Plugin settings are kept in OctoPrint's configuration, so reinstalling them brings them back as they were. Single-file plugins in OctoPrint's plugin folder carry over without reinstalling.

## Other image changes

The image uses `/config` as its data directory. The chart keeps the old `/config/octoprint` basedir, so existing settings, uploads, timelapses and single-file plugins carry over. Python plugins live in `/config/plugins`.

If you configured absolute paths containing `/octoprint` in `config.yaml` or in plugin settings, change them to `/config`.

The image no longer bundles the mjpg-streamer and haproxy webcam setup from the old Docker Hub image. The `ENABLE_MJPG_STREAMER`, `MJPG_STREAMER_INPUT` and `CAMERA_DEV` options were removed. If you used the built-in webcam streamer, point the Classic Webcam plugin at an external stream instead.

## Volume permissions

The old image ran as root, while the TrueForge image runs as UID/GID 568. On standard PVCs, the pod's `fsGroup` normally keeps the existing data writable. If you use `hostPath` or NFS storage that ignores `fsGroup`, give UID/GID 568 write access to the volume before upgrading.

## Not ready yet?

Stay on chart version 20.x.
