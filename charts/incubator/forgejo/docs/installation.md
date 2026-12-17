---
title: Installation Notes
---

## Admin account

The chart creates the initial admin user (`admin.username`, default `forgejoadmin`)
on first start. The password comes from the chart Secret and **defaults to the
visible placeholder `PLACEHOLDERPASSWORD`**: set `admin.password` to a unique
credential *before* the first start, or the account is created with a known
password. With `admin.passwordMode: keepUpdated` the chart syncs the password on
every start; with `initialOnlyNoReset` / `initialOnlyRequireReset` it only
creates the account on first start and never touches an existing one.

## Database

By default the chart enables the `postgresql` dependency in `mode: operator`,
which requires the CloudNativePG operator to be installed in the cluster.
Set `dependencies.postgresql.mode: standalone` for a plain PostgreSQL server
without the operator.

## URL and ingress

Without an ingress, `ROOT_URL` falls back to the node IP, which breaks OAuth2
flows and git over HTTP. Enable an ingress (or a route on OpenShift) for any
real use.

## SSH

Forgejo's internal SSH server listens on the `ssh` service port (default 2222).
git over SSH uses `ssh://git@<host>:2222/<user>/<repo>.git`; the clone URLs shown
in the web UI reflect the `ingress` host and `service.ssh.ports.ssh.port`.
