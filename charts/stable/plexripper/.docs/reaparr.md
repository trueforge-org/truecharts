---
title: PlexRipper is now Reaparr
---

# PlexRipper is now Reaparr

PlexRipper has been renamed to **Reaparr**. TrueCharts maintains a separate
[Reaparr chart](https://truecharts.org/charts/stable/reaparr/) for the current application.
For new installations, use that chart rather than the legacy PlexRipper chart.

## Project links

- [Reaparr website and documentation](https://www.reaparr.rocks/)
- [Reaparr source code](https://github.com/Reaparr/Reaparr)
- [Reaparr chart source and configuration](https://github.com/trueforge-org/truecharts/tree/master/charts/stable/reaparr)

## Existing PlexRipper installations

This page is a rename notice, not a tested migration procedure. Do not assume that
replacing the container image or switching charts in place will preserve a working installation.

Before making changes:

- Back up configuration and database files, and record the existing chart values and storage mappings.
- Compare the PlexRipper and Reaparr chart configuration, including persistent storage and container mount paths.
- Review the [upstream storage documentation](https://www.reaparr.rocks/docs/installation/docker).
  It documents `/Config` with a capital `C`; check the actual mappings in your deployment.
- Test the proposed change using copies of persistent data before modifying the existing installation.

For chart-specific guidance, use the support links on the Reaparr chart page.
