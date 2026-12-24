{{/* Resolve the managed VectorChord image for both the Cluster and its clients. */}}
{{/* Call this template:
{{ include "tc.v1.common.lib.cnpg.cluster.vectorchordImage" (dict "rootCtx" $) | fromJson }}
rootCtx: The root context of the chart.
Returns an empty map for combined images, including user overrides.
*/}}
{{- define "tc.v1.common.lib.cnpg.cluster.vectorchordImage" -}}
  {{- $rootCtx := .rootCtx -}}
  {{- $operator := $rootCtx.Values.dependencies.postgresql.operator -}}
  {{- $major := $operator.pgVersion | default $rootCtx.Values.global.fallbackDefaults.cnpg.pgVersion | toString -}}
  {{- $image := dict -}}
  {{- if and (eq $operator.type "vectorchord") (eq $major "18") (not $operator.cluster.imageName)
             (semverCompare ">=1.35-0" $rootCtx.Capabilities.KubeVersion.Version) -}}
    {{/* Compare against the library defaults before the parent chart's overrides were merged. */}}
    {{- $bundled := $rootCtx.Values.postgresVectorchord18Image -}}
    {{- $defaults := $rootCtx.Subcharts.common.Values.postgresVectorchord18Image -}}
    {{- if and (eq $bundled.repository $defaults.repository) (eq $bundled.tag $defaults.tag) -}}
      {{- $image = include "tc.v1.common.lib.container.imageSelector" (dict "rootCtx" $rootCtx "objectData" (dict "imageSelector" "postgresVchord18ExtensionImage")) | fromJson -}}
      {{- if not (regexMatch "^[0-9]+[.][0-9]+[.][0-9]+-18(@sha256:[a-f0-9]{64})?$" $image.tag) -}}
        {{- fail "CNPG Cluster - Expected [postgresVchord18ExtensionImage.tag] to use the format <version>-18 with an optional digest" -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}
  {{- $image | mustToJson -}}
{{- end -}}
