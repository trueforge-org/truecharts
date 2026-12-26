{{/* Secret rendered data */}}
{{/* Returns the data of a secret as YAML, after dropEmptyKeys and tpl are applied.
Certificate and imagePullSecret data bypass tpl. Service account tokens can omit data.
Shared by the secret class and the checksum helpers, so both always agree.
Call this template:
{{ include "tc.v1.common.lib.secret.renderData" (dict "rootCtx" $ "objectData" $objectData) }}
*/}}
{{- define "tc.v1.common.lib.secret.renderData" -}}
  {{- $rootCtx := .rootCtx -}}
  {{- $objectData := .objectData -}}
  {{- if or (not $objectData.data) (mustHas $objectData.type (list "certificate" "imagePullSecret")) -}}
    {{- toYaml $objectData.data -}}
  {{- else -}}
    {{- include "tc.v1.common.lib.util.renderData" (dict "rootCtx" $rootCtx "objectData" $objectData "caller" "Secret") -}}
  {{- end -}}
{{- end -}}
