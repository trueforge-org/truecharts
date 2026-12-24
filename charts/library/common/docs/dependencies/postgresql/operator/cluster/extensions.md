---
title: extensions
---

:::note

- See the [Full Examples](/truecharts-common/dependencies/postgresql/operator/cluster/extensions#full-examples) section for complete examples.

:::

## Appears in

- `.Values.dependencies.postgresql.operator.cluster.extensions`

---

## `extensions`

Additional CloudNativePG image volumes for PostgreSQL 18 and later. Each name must be unique. Mounting the files does not activate the extension in a database.

| Field | Value |
| --- | --- |
| Key | `dependencies.postgresql.operator.cluster.extensions` |
| Type | `list of map` |
| Required | ❌ |
| Helm `tpl` | ❌ |
| Default | `[]` |

---

## `[]`

| Field | Value |
| --- | --- |
| Key | `dependencies.postgresql.operator.cluster.extensions[]` |
| Type | `map` |
| Required | ❌ |
| Helm `tpl` | ❌ |
| Default | unset |

---

## `[].name`

Unique extension name used for the volume mount.

| Field | Value |
| --- | --- |
| Key | `dependencies.postgresql.operator.cluster.extensions[].name` |
| Type | `string` |
| Required | ✅ |
| Helm `tpl` | ❌ |
| Default | unset |
| Pattern | `^[a-z0-9]([a-z0-9_-]{0,57}[a-z0-9])?$` |

---

## `[].image`

OCI image containing the extension files.

| Field | Value |
| --- | --- |
| Key | `dependencies.postgresql.operator.cluster.extensions[].image` |
| Type | `map` |
| Required | ✅ |
| Helm `tpl` | ❌ |
| Default | unset |

---

## `[].image.reference`

Full extension image reference for the PostgreSQL major version and architecture.

| Field | Value |
| --- | --- |
| Key | `dependencies.postgresql.operator.cluster.extensions[].image.reference` |
| Type | `string` |
| Required | ✅ |
| Helm `tpl` | ❌ |
| Default | unset |
| Length | 1 to … |

---

## `[].image.pullPolicy`

When Kubernetes pulls the extension image.

| Field | Value |
| --- | --- |
| Key | `dependencies.postgresql.operator.cluster.extensions[].image.pullPolicy` |
| Type | `string` |
| Required | ❌ |
| Helm `tpl` | ❌ |
| Default | unset |
| Allowed values | `"Always"`, `"IfNotPresent"`, `"Never"` |

---

## Full Examples

A small example, built from the schema. It shows the keys that the page needs.

```yaml
dependencies:
  postgresql:
    operator:
      cluster:
        extensions:
          - name: example
            image:
              reference: example
```
