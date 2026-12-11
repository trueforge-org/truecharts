---
title: Upgrading to chart 21.0.0 (OctoPrint 2.0.3)
---

:::danger

Chart version 21.0.0 moves OctoPrint to the `ghcr.io/octoprint/octoprint` image, which runs Python 3.13 instead of Python 3.10. Your settings, users, uploaded files and timelapses carry over, but plugins installed through the Plugin Manager must be reinstalled after the upgrade.

:::

The old Docker Hub image (`octoprint/octoprint`) no longer receives updates. Python 3.10 has reached end of life, and OctoPrint shows a warning about it roughly every 30 days.

See the upstream [Upgrading to the Python 3.13 images](https://github.com/OctoPrint/octoprint-docker#upgrading-to-the-python-313-images) guide for the full explanation.

## Before upgrading

1. In OctoPrint, open **Settings » Backup & Restore**, create a backup and download it.
2. Open **Settings » Plugin Manager** and click **Export**. This downloads your plugin list as `plugin_list.json`.
3. If you use plugins through the Plugin Manager, keep both files somewhere safe until the upgrade is finished.

## After upgrading

1. Open **Settings » Plugin Manager**, click **Get More**, and use **... from an uploaded file** to upload `plugin_list.json`.
2. Restart OctoPrint when asked, and check that your plugins are installed and working.
3. Optional: remove the old Python 3.10 plugin packages to free up space. Run this inside the OctoPrint container, for example with `kubectl exec` (replace the namespace and deployment name):

   ```shell
   kubectl exec -n <namespace> deploy/octoprint -- rm -rf /octoprint/plugins/lib/python3.10
   ```

Plugin settings are kept in OctoPrint's configuration, so reinstalling them brings them back as they were.

## Not ready yet?

Stay on chart version 20.x. The last image on the old Python is also available upstream as `ghcr.io/octoprint/octoprint:2.0.2-python3.10`, but it no longer receives updates.
