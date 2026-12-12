---
applyTo: "charts/stable/*/values.yaml,charts/incubator/*/values.yaml,charts/stable/*/ci/**,charts/incubator/*/ci/**"
paths:
  - "charts/stable/*/values.yaml"
  - "charts/incubator/*/values.yaml"
  - "charts/stable/*/ci/**"
  - "charts/incubator/*/ci/**"
description: "Rules for application chart values.yaml and ci values: common schema, images, naming, security, persistence, databases and caches"
---

# Application chart values

These rules apply to `values.yaml` and `ci/*-values.yaml` of application charts. They add to [`charts.instructions.md`](charts.instructions.md) and [`AGENTS.md`](../../AGENTS.md).

- Keep the first line of every `values.yaml` and every `ci/*-values.yaml` exactly: `# yaml-language-server: $schema=./values.schema.json`. The chart's committed `values.schema.json` only has a file `$ref` to `../../library/common/values.schema.json` (Helm does not allow URLs). CI and the release replace it with the full `common` schema for the `common` version in `Chart.yaml`, with `.github/scripts/embed_common_schema.sh`. Run that script on the chart before a local `helm lint` or `helm template`, and never commit the result (restore it with `git checkout -- <chart>/values.schema.json`).
- Every key must be valid for the `common` values schema (`charts/library/common/values.schema.json`). CI validates every chart's `values.yaml` against it.
- Only set values that differ from the `common` defaults in `charts/library/common/values.yaml`. Do not copy defaults.
- Images: `image: { repository, pullPolicy: IfNotPresent, tag: <version>@sha256:<digest> }`. Put extra images in `<name>Image` keys (e.g. `postgresImage`) and select them in containers with `imageSelector: <name>Image`.
- The primary workload, container, service and port are named `main`. Keep existing object names, ports, keys and persistence `mountPath`s stable, because renaming them breaks upgrades and needs a **major** bump.
- Keep the restricted security defaults of `common` (see `AGENTS.md` → Security). Relax one (e.g. `runAsUser: 0`, `readOnlyRootFilesystem: false`, an added capability) only when the app requires it, and leave a short comment explaining why.
- Give credentials with `secretKeyRef` to a Secret, never as plain `env` values or in a `configmap`. Plain values are fine for hosts and ports.
- `externalSecret` and `networkPolicy` are available, but do not enable them by default.
- All user data and configuration must be stored on `persistence` volumes and survive restarts and upgrades.
- Most `common` value strings are rendered with `tpl`, so you can reference other values, e.g. `"{{ .Values.service.main.ports.main.port }}"`.
- The app must work without manual config-file editing, with sensible, secure defaults.

## Recommended defaults

- When the app supports PostgreSQL, enable `dependencies.postgresql` by default and make the chart use it. SQLite and other local-file databases are not a recommended setup on Kubernetes (they break with multiple replicas), so never make one the default when the app offers a server database. Do not add dedicated values keys, `ci/` files or docs for the SQLite setup; users who want it override the `env` themselves.
- When the chart needs credentials or keys, enable the chart Secret by default (`secret.<name>.enabled: true`) and give them to the container with `secretKeyRef`. Do not add template logic that enables or disables the Secret based on other values.
- Never ship an app's upstream default login or an empty password. When the app creates an initial admin account, set the password in the chart Secret to a visible placeholder such as `PLACEHOLDERPASSWORD`, reference it with `secretKeyRef`, and document that the user must override it before or right after the first start. The initial value only applies when the app creates the account; existing accounts must change the password in the app.
- Add optional features (e.g. metrics) only when they are complete and secure. Do not ship a half-configured feature: an endpoint that needs credentials must get them from a Secret, and a feature that is not wired correctly is left out.

## Databases and caches

Use the built-in options of `common`, never Helm chart dependencies or custom deployments. Never set a real password in the chart values; dependency passwords come from the dependency Secret, and chart Secrets use the visible placeholders such as `PLACEHOLDERPASSWORD`.

- PostgreSQL: enable `dependencies.postgresql` (set `postgresqlUsername` and `postgresqlDatabase` in `depconfig`). It defaults to `mode: operator`, a single CloudNativePG cluster configured in `dependencies.postgresql.operator`. `mode: standalone` merges a plain PostgreSQL server instead.
- Valkey (also for apps that expect Redis) and MariaDB: enable `dependencies.valkey` or `dependencies.mariadb`, and only override what the app needs.
- The connection details are in the `<release>-postgresqlcreds`, `<release>-valkeycreds` and `<release>-mariadbcreds` Secrets, e.g. `postgresql-password`, `valkey-password` or `mariadb-password`. Load credentials from them with `secretKeyRef` and `expandObjectName: false`:

  ```yaml
  env:
    REDIS_HOST: '{{ .Values.dependencies.valkey.depconfig.creds.plainhost | trimAll "\"" }}'
    REDIS_PASSWORD:
      secretKeyRef:
        expandObjectName: false
        name: '{{ printf "%s-%s" .Release.Name "valkeycreds" }}'
        key: valkey-password
  ```

- The same details are in `.Values.dependencies.<name>.depconfig.creds`, as quoted strings. Use `plainhost` and `plainport` with `| trimAll "\""`, and prefer the prebuilt connection strings (`complete`, `urlnossl`, `jdbc` and their `RO` variants) over building or hardcoding one. A password from `creds` only goes into a Secret, never into a plain `env` value.
- `dependencies.postgresql`, `mariadb`, `valkey`, `mongodb`, `clickhouse` and `memcached` are predefined in the `values.yaml` of `common` and disabled by default. The legacy top-level `redis`, `cnpg`, `valkey`, `mariadb`, `mongodb`, `clickhouse` and `memcached` keys fail rendering when enabled (the `solr` key always fails, as Solr was removed). Move them to `dependencies.<name>` (`redis` becomes `valkey`, `cnpg` becomes `postgresql`). See `charts/library/common/docs/dependencies/index.md`.
