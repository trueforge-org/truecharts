---
title: Upgrading to Wiki.js 3.x (chart 22.0.0)
---

:::danger

Chart version 22.0.0 moves Wiki.js from 2.x to 3.x. Wiki.js 3.x can not use a 2.x database: it detects the 2.x tables, logs `UPGRADING FROM A 2.x INSTALLATION IS NOT YET SUPPORTED` and exits, so the pod keeps restarting.

:::

## Existing 2.x installations

- Stay on chart version 21.x.x until Wiki.js supports upgrading from 2.x. Do not update to chart 22.0.0 or later.
- Moving to 3.x means starting with a new, empty database, for example by installing the chart as a new app. Your 2.x content is not migrated.
- Make a backup of your 2.x database before you change anything.

## New installations

New installations start with an empty database and work without extra steps.
