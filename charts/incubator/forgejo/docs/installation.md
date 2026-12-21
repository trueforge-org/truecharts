---
title: Installation
---

## Before installing

- Replace `dependencies.postgresql.depconfig.password`; its default is the visible placeholder `PLACEHOLDERPASSWORD`.
- The default PostgreSQL `operator` mode requires the CloudNativePG operator.

## First sign-in

The installer is locked and registration is initially open. The first registered user becomes the administrator. After creating that account, set `workload.main.podSpec.containers.main.env.FORGEJO__service__DISABLE_REGISTRATION` to `"true"` and upgrade the release to disable public registration.

Alternatively, set `FORGEJO__service__DISABLE_REGISTRATION` to `"true"` before the first start and create the administrator from the running container instead:

```sh
kubectl exec -it deployment/<release>-forgejo -- forgejo admin user create \
  --admin --username forgejoadmin --email admin@example.com --random-password
```

The command prints the generated password. Adjust the deployment name to your release name.
