---
title: Image
---

:::note

- Examples under each key are only to be used as a placement guide
- See the [Full Examples](/truecharts-common/image#full-examples) section for complete examples.

:::

## Appears in

- `.Values.clickhouseImage`
- `.Values.codeserverImage`
- `.Values.gluetunImage`
- `.Values.image`
- `.Values.kubectlImage`
- `.Values.mariadbClientImage`
- `.Values.mariadbImage`
- `.Values.memcachedImage`
- and 28 more places

---

## `image`

The main image of the chart, used by containers that do not select another image with `imageSelector`. See [image](/truecharts-common/image).

| Field | Value |
| --- | --- |
| Key | `image` |
| Type | `map` |
| Required | ✅ |
| Helm `tpl` | ❌ |
| Default | See below |

Default value:

```yaml
repository: oci.trueforge.org/containerforge/whoami
pullPolicy: IfNotPresent
tag: 1.12.0@sha256:9ed5d0de8d00aeb16d2788a533da2b0739799592977f72e63c49bfee9459b2d7
```

---

## `image.repository`

Repository of the image, without the tag.

| Field | Value |
| --- | --- |
| Key | `image.repository` |
| Type | `string` |
| Required | ✅ |
| Helm `tpl` | ❌ |
| Default | `""` |

Example

```yaml
image:
  repository: oci.trueforge.org/containerforge/whoami
```

---

## `image.pullPolicy`

When Kubernetes pulls the image: `Always`, `IfNotPresent` or `Never`.

| Field | Value |
| --- | --- |
| Key | `image.pullPolicy` |
| Type | `string` |
| Required | ✅ |
| Helm `tpl` | ❌ |
| Default | `"IfNotPresent"` |

---

## `image.tag`

Tag of the image. Pin it by digest, as `<version>@sha256:<digest>`.

| Field | Value |
| --- | --- |
| Key | `image.tag` |
| Type | `string` |
| Required | ✅ |
| Helm `tpl` | ❌ |
| Default | `""` |

Example

```yaml
image:
  tag: 1.12.0@sha256:9ed5d0de8d00aeb16d2788a533da2b0739799592977f72e63c49bfee9459b2d7
```

---

## Linked objects

| Key | Type | Description |
| --- | --- | --- |
| `gluetunImage` | `map` | Image of the gluetun VPN client, used by the gluetun addon. |
| `netshootImage` | `map` | Image of netshoot, a network troubleshooting toolbox, used by the netshoot addon. |
| `tailscaleImage` | `map` | Image of Tailscale, used by the tailscale addon. |
| `codeserverImage` | `map` | Image of code-server, used by the codeserver addon. |
| `ubuntuImage` | `map` | Image of Ubuntu, used by the init containers that fix permissions (autoperms) and by the wait-for-database init containers. |
| `kubectlImage` | `map` | Image of kubectl, for containers that select it with `imageSelector: kubectlImage`. |
| `postgresClientImage` | `map` | Image of the PostgreSQL client, used by the init container that waits for the postgresql dependency. |
| `postgresql18Image` | `map` | Image of the postgresql dependency (PostgreSQL 18), used when `dependencies.postgresql` runs in standalone mode. |
| `clickhouseImage` | `map` | Image of the clickhouse dependency. |
| `mariadbImage` | `map` | Image of the mariadb dependency. |
| `memcachedImage` | `map` | Image of the memcached dependency. |
| `mongodbImage` | `map` | Image of the mongodb dependency. |
| `valkeyImage` | `map` | Image of the valkey dependency, used in `standalone` mode and, via `dependencies.valkey.operator.imageSelector`, for the nodes in `operator` mode. |
| `valkeyExporterImage` | `map` | Image of the metrics exporter of the valkey dependency in `operator` mode, selected by `dependencies.valkey.operator.exporter.imageSelector`. |
| `mariadbClientImage` | `map` | Image of the MariaDB client, used by the init container that waits for the mariadb dependency. |
| `valkeyClientImage` | `map` | Image of the Valkey client tools, used by the init container that waits for the valkey dependency. |
| `mongodbClientImage` | `map` | Image of the MongoDB shell, used by the init container that waits for the mongodb dependency. |
| `postgres15Image` | `map` | Image of PostgreSQL 15 (CloudNativePG), used by CNPG clusters of the postgresql dependency with `pgVersion: 15`. |
| `postgres16Image` | `map` | Image of PostgreSQL 16 (CloudNativePG), used by CNPG clusters of the postgresql dependency with `pgVersion: 16`. |
| `postgres17Image` | `map` | Image of PostgreSQL 17 (CloudNativePG), used by CNPG clusters of the postgresql dependency with `pgVersion: 17`. |
| `postgres18Image` | `map` | Image of PostgreSQL 18 (CloudNativePG), used by CNPG clusters of the postgresql dependency with `pgVersion: 18`. |
| `postgres19Image` | `map` | Image of PostgreSQL 19 (CloudNativePG), used by CNPG clusters of the postgresql dependency with `pgVersion: 19`. |
| `postgresPostgis15Image` | `map` | Image of PostgreSQL 15 with PostGIS (CloudNativePG), used by CNPG clusters with `pgVersion: 15` and the `postgis` type. |
| `postgresPostgis16Image` | `map` | Image of PostgreSQL 16 with PostGIS (CloudNativePG), used by CNPG clusters with `pgVersion: 16` and the `postgis` type. |
| `postgresPostgis17Image` | `map` | Image of PostgreSQL 17 with PostGIS (CloudNativePG), used by CNPG clusters with `pgVersion: 17` and the `postgis` type. |
| `postgresPostgis18Image` | `map` | Image of PostgreSQL 18 with PostGIS (CloudNativePG), used by CNPG clusters with `pgVersion: 18` and the `postgis` type. |
| `postgresPostgis19Image` | `map` | Image of PostgreSQL 19 with PostGIS (CloudNativePG), used by CNPG clusters with `pgVersion: 19` and the `postgis` type. |
| `postgresVectors15Image` | `map` | Image of PostgreSQL 15 with pgvecto.rs (CloudNativePG), used by CNPG clusters with `pgVersion: 15` and the `vectors` type. |
| `postgresVectors16Image` | `map` | Image of PostgreSQL 16 with pgvecto.rs (CloudNativePG), used by CNPG clusters with `pgVersion: 16` and the `vectors` type. |
| `postgresVectors17Image` | `map` | Image of PostgreSQL 17 with pgvecto.rs (CloudNativePG), used by CNPG clusters with `pgVersion: 17` and the `vectors` type. |
| `postgresVectorchord15Image` | `map` | Image of PostgreSQL 15 with VectorChord (CloudNativePG), used by CNPG clusters with `pgVersion: 15` and the `vectorchord` type. |
| `postgresVectorchord16Image` | `map` | Image of PostgreSQL 16 with VectorChord (CloudNativePG), used by CNPG clusters with `pgVersion: 16` and the `vectorchord` type. |
| `postgresVectorchord17Image` | `map` | Image of PostgreSQL 17 with VectorChord (CloudNativePG), used by CNPG clusters with `pgVersion: 17` and the `vectorchord` type. |
| `postgresVectorchord18Image` | `map` | Image of PostgreSQL 18 with VectorChord (CloudNativePG), used by CNPG clusters with `pgVersion: 18` and the `vectorchord` type. |
| `postgresVchord19ExtensionImage` | `map` | PGSTY VectorChord extension image for CloudNativePG PostgreSQL 19. Requires Kubernetes 1.35+, CloudNativePG 1.27+ and a runtime with image volume support. |

---

## Full Examples

### Main image

The main image is used by every container that does not select another image with `imageSelector`. Pin it by digest:

```yaml
image:
  repository: oci.trueforge.org/containerforge/example
  pullPolicy: IfNotPresent
  tag: 1.2.3@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef

workload:
  main:
    enabled: true
    primary: true
    podSpec:
      containers:
        main:
          enabled: true
          primary: true
          imageSelector: image
```

### More images and imageSelector

Every key ending in `Image` on the root of the values defines an image. A container picks one by name with `imageSelector`:

```yaml
image:
  repository: oci.trueforge.org/containerforge/example
  pullPolicy: IfNotPresent
  tag: 1.2.3@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef

migrationImage:
  repository: oci.trueforge.org/containerforge/example-migrate
  pullPolicy: Always
  tag: 1.2.3@sha256:fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210

workload:
  main:
    enabled: true
    primary: true
    podSpec:
      initContainers:
        migrate:
          enabled: true
          type: init
          imageSelector: migrationImage
      containers:
        main:
          enabled: true
          primary: true
          imageSelector: image
```

### Images used by common

Common ships the images for its addons, dependencies and helper containers. They are defined by the chart and can be overridden in the same way:

```yaml
gluetunImage:
  repository: oci.trueforge.org/containerforge/gluetun
  pullPolicy: IfNotPresent
  tag: 3.40.0@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef

postgresql18Image:
  repository: oci.trueforge.org/containerforge/postgresql
  pullPolicy: IfNotPresent
  tag: 18.0.0@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef

valkeyImage:
  repository: oci.trueforge.org/containerforge/valkey
  pullPolicy: IfNotPresent
  tag: 9.0.4@sha256:7c358fce35009fa5db66d5482205c8f1a688856864b48f1a0cb39284c62a9490
```

The CloudNativePG images follow the `pgVersion` and `type` of the cluster, for example `postgres17Image` for `pgVersion: 17` and `postgresPostgis17Image` for the `postgis` type:

```yaml
postgres17Image:
  repository: oci.trueforge.org/containerforge/cloudnative-pg
  pullPolicy: IfNotPresent
  tag: 17.6.0@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef

dependencies:
  postgresql:
    enabled: true
    operator:
      pgVersion: 17
```
