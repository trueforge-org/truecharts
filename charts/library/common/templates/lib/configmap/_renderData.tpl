{{/* Configmap rendered data */}}
{{/* Returns the data of a configmap as YAML, after dropEmptyKeys and tpl are applied.
Shared by the configmap class and the checksum helpers, so both always agree.
Call this template:
{{ include "tc.v1.common.lib.configmap.renderData" (dict "rootCtx" $ "objectData" $objectData) }}
*/}}
{{- define "tc.v1.common.lib.configmap.renderData" -}}
  {{- $rootCtx := .rootCtx -}}
  {{- $objectData := .objectData -}}
  {{- include "tc.v1.common.lib.util.renderData" (dict "rootCtx" $rootCtx "objectData" $objectData "caller" "ConfigMap") -}}
{{- end -}}
