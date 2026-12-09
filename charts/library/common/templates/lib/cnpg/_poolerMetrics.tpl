{{/* CNPG Pooler Metrics */}}
{{/* Call this template:
{{ include "tc.v1.common.lib.cnpg.metrics.pooler" (dict "poolerName" $poolerName "namespace" $namespace) }}

poolerName: The name of the Pooler object.
namespace: The namespace of the Pooler object.
*/}}
{{- define "tc.v1.common.lib.cnpg.metrics.pooler" -}}
{{- $poolerName := .poolerName }}
enabled: true
type: podmonitor
dependency: true
namespace: {{ .namespace }}
selector:
  matchLabels:
    cnpg.io/poolerName: {{ $poolerName }}
endpoints:
  - port: metrics
{{- end -}}

{{/* CNPG Cluster Metrics */}}
{{/* Replaces the deprecated PodMonitor that the operator creates with [spec.monitoring.enablePodMonitor]
{{ include "tc.v1.common.lib.cnpg.metrics.cluster" (dict "clusterName" $clusterName "namespace" $namespace) }}

clusterName: The name of the CNPG Cluster object.
namespace: The namespace of the CNPG Cluster object.
*/}}
{{- define "tc.v1.common.lib.cnpg.metrics.cluster" -}}
{{- $clusterName := .clusterName }}
enabled: true
type: podmonitor
dependency: true
namespace: {{ .namespace }}
selector:
  matchLabels:
    cnpg.io/cluster: {{ $clusterName }}
    cnpg.io/podRole: instance
endpoints:
  - port: metrics
{{- end -}}

{{/* Adds a metrics object to .Values.metrics, so the metrics spawner renders it */}}
{{/* Call this template:
{{ include "tc.v1.common.lib.cnpg.metrics.add" (dict "rootCtx" $rootCtx "name" $name "metrics" $metrics) }}
*/}}
{{- define "tc.v1.common.lib.cnpg.metrics.add" -}}
  {{- $rootCtx := .rootCtx -}}
  {{- if not (kindIs "map" $rootCtx.Values.metrics) -}}
    {{- $_ := set $rootCtx.Values "metrics" dict -}}
  {{- end -}}
  {{- $_ := set $rootCtx.Values.metrics .name .metrics -}}
{{- end -}}
