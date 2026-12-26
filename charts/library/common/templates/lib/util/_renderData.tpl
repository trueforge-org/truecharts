{{/* Rendered data of a Secret or ConfigMap */}}
{{/* Returns the data as YAML, after dropEmptyKeys and tpl are applied to each value.
Values are rendered before they are serialized, so their content can not break the YAML.
Call this template:
{{ include "tc.v1.common.lib.util.renderData" (dict "rootCtx" $ "objectData" $objectData "caller" "Secret") }}

rootCtx: The root context of the chart.
objectData:
  data: The data of the object.
  dropEmptyKeys: Drop keys with an empty value. (Optional)
caller: The kind of the object, used in error messages.
*/}}
{{- define "tc.v1.common.lib.util.renderData" -}}
  {{- $rootCtx := .rootCtx -}}
  {{- $objectData := .objectData -}}
  {{- $caller := .caller -}}

  {{/* A value supplies its own indentation when it uses nindent, or when a line starts
       with a trimmed include, tpl or template, which can use nindent internally. */}}
  {{- $indentRegex := `nindent|(^|\n)[ \t]*\{\{-\s*(\(\s*)*(include|tpl|template)\b` -}}

  {{- $dropEmpty := include "tc.v1.common.lib.util.dropEmptyKeys" (dict "rootCtx" $rootCtx "objectData" $objectData) -}}
  {{- $data := dict -}}
  {{- $entries := list -}}
  {{- range $key, $value := $objectData.data -}}
    {{- $templated := and (kindIs "string" $value) (contains "{{" $value) -}}
    {{- $rendered := $value -}}
    {{- $blockTemplate := "" -}}
    {{- if and $templated (contains "\n" $value) (mustRegexMatch $indentRegex $value) -}}
      {{- $blockTemplate = toYaml (dict "content" $value) -}}
    {{- end -}}
    {{/* Only literal blocks supply an indentation context for nindent. */}}
    {{- $block := "" -}}
    {{- if hasPrefix "content: |" $blockTemplate -}}
      {{- $block = tpl $blockTemplate $rootCtx | printf "%s\n" -}}
      {{/* Without its own line break, the output lands on the header line: it is not
           indented by a helper, so it must be rendered as is. */}}
      {{- if and (not (contains "nindent" $value)) (not (mustRegexMatch `^content: \|[0-9+-]*[ \t]*\n` $block)) -}}
        {{- $block = "" -}}
      {{- end -}}
    {{- end -}}
    {{- if $block -}}
      {{/* Decode one isolated block so YAML removes the outer indent and keeps nested whitespace.
           Lines outside the block would be lost (comments) or become other keys, so every
           line except the header must still be there. */}}
      {{- $decoded := fromYaml $block -}}
      {{- $lines := mustRegexFindAll `[^\n]*\S[^\n]*` $block -1 | len -}}
      {{- $decodedLines := mustRegexFindAll `[^\n]*\S[^\n]*` (toString $decoded.content) -1 | len -}}
      {{- if or (ne (len $decoded) 1) (not (kindIs "string" $decoded.content)) (ne $lines (add1 $decodedLines | int)) -}}
        {{- fail (printf "%s - Expected [data.%s] to render as a single YAML block" $caller $key) -}}
      {{- end -}}
      {{- $rendered = $decoded.content -}}
    {{- else if $templated -}}
      {{- $rendered = tpl $value $rootCtx -}}
      {{/* A trimmed action on the first line leaves only its line break behind. Drop it, so
           the content (e.g. a shebang) stays on the first line. */}}
      {{- if and (contains "\n" $value) (hasPrefix "{{-" (trim $value)) -}}
        {{- $rendered = trimPrefix "\n" $rendered -}}
      {{- end -}}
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
