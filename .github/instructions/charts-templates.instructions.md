---
applyTo: "charts/stable/*/templates/**,charts/incubator/*/templates/**"
paths:
  - "charts/stable/*/templates/**"
  - "charts/incubator/*/templates/**"
description: "Rules for custom templates in application charts"
---

# Application chart templates

These rules apply to `templates/` of application charts. They add to [`charts.instructions.md`](charts.instructions.md) and [`AGENTS.md`](../../AGENTS.md).

Charts are thin wrappers. A new chart needs only the loader:

```gotemplate
{{/* templates/common.yaml */}}
{{ include "tc.v1.common.loader.all" . }}
```

Only add templates when values alone are not enough, and never hand-write Kubernetes manifests. Do not wrap or reimplement `common` behavior. Keep database, credentials and Secret choices in `values.yaml`, not in template branches (golden rule 13 in [`AGENTS.md`](../../AGENTS.md)); users override `env` for another setup. If a template really is needed, follow the existing pattern (see `charts/stable/anonaddy`):

```yaml
{{/* templates/common.yaml */}}
{{- include "tc.v1.common.loader.init" . -}}

{{- $secrets := include "<chart>.secrets" . | fromYaml -}}
{{- if $secrets -}}
  {{- $_ := set .Values.secret "<chart>-secrets" $secrets -}}
{{- end -}}

{{- include "tc.v1.common.loader.apply" . -}}
```

- Define helpers in `templates/_<name>.tpl`, named `<chart>.<name>`.
- Read `enabled` flags with `tc.v1.common.lib.util.enabled`, and compare the result with `"true"`. A plain `if` treats `"false"` and `"{{ false }}"` as true, so the chart renders references to an object that the `common` spawner did not create:

  ```gotemplate
  {{- $enabled := include "tc.v1.common.lib.util.enabled" (dict
        "rootCtx" $ "objectData" .Values.dependencies.postgresql
        "name" "postgresql" "caller" "PostgreSQL" "key" "dependencies.postgresql") -}}
  {{- if eq $enabled "true" }}
  ```

- Do not hardcode a dependency's host, port, password or Secret name. Use the values that `common` resolves in `.Values.dependencies.<name>.depconfig.creds`, or reference the generated `<release>-<name>creds` Secret with `secretKeyRef` and `expandObjectName: false`. The dependency details are in [`charts-values.instructions.md`](charts-values.instructions.md).
- Memcached is the exception: `dependencies.memcached` has no `depconfig.creds` and no generated credentials Secret. Connect to the `<release>-memcached-main` Service on port `11211`; see `charts/library/common/docs/dependencies/index.md`.
- Never use Helm `lookup` or `randAlphaNum` in templates (common and charts). They are strictly prohibited, also as a fallback. Dependency passwords default to the visible placeholders `PLACEHOLDERPASSWORD` / `PLACEHOLDERROOTPASSWORD`, the render fails when a password is set empty, and charts or users must override the placeholder.
