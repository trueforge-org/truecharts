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
    {{- $dropEmpty := include "tc.v1.common.lib.util.dropEmptyKeys" (dict "rootCtx" $rootCtx "objectData" $objectData) -}}
    {{- $data := dict -}}
    {{- $entries := list -}}
    {{- range $key, $value := $objectData.data -}}
      {{- $templated := and (kindIs "string" $value) (contains "{{" $value) -}}
      {{- $rendered := $value -}}
      {{- $blockTemplate := "" -}}
      {{- if and $templated (contains "\n" $value) (contains "nindent" $value) -}}
        {{- $blockTemplate = toYaml (dict "content" $value) -}}
      {{- end -}}
      {{/* Only literal blocks supply an indentation context for nindent. Decode one
           isolated block so YAML removes the outer indent and keeps nested whitespace. */}}
      {{- if hasPrefix "content: |" $blockTemplate -}}
        {{- $block := tpl $blockTemplate $rootCtx | printf "%s\n" | fromYaml -}}
        {{- if or (ne (len $block) 1) (not (kindIs "string" $block.content)) -}}
          {{- fail (printf "Secret - Expected [data.%s] to render as a single YAML block" $key) -}}
        {{- end -}}
        {{- $rendered = $block.content -}}
      {{- else if $templated -}}
        {{- $rendered = tpl $value $rootCtx -}}
      {{- end -}}
      {{- if and $dropEmpty (mustHas $rendered (list nil "")) -}}
        {{- continue -}}
      {{- end -}}
      {{- if and $templated (not (contains "\n" $value)) -}}
        {{/* Quote the result so YAML cannot fold or strip newlines supplied by tpl. */}}
        {{- $entries = mustAppend $entries (printf "%s: %s" (toYaml $key) (quote $rendered)) -}}
      {{- else -}}
        {{- $_ := set $data $key $rendered -}}
      {{- end -}}
    {{- end -}}
    {{- if $data -}}
      {{- $entries = mustAppend $entries (toYaml $data) -}}
    {{- end -}}
    {{- join "\n" $entries | default "{}" -}}
  {{- end -}}
{{- end -}}
