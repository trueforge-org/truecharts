{{/* Init Containers */}}
{{/* Call this template:
{{ include "tc.v1.common.lib.pod.initContainerSpawner" (dict "rootCtx" $ "objectData" $objectData) }}
rootCtx: The root context of the chart.
objectData: The object data to be used to render the Pod.
*/}}
{{- define "tc.v1.common.lib.pod.initContainerSpawner" -}}
  {{- $rootCtx := .rootCtx -}}
  {{- $objectData := .objectData -}}

  {{- $initContainers := (dict  "system" list
                                "init" list
                                "install" list
                                "upgrade" list) -}}

  {{- $types := (list "system" "init" "install" "upgrade") -}}

  {{- $mergedContainers := $objectData.podSpec.initContainers -}}

  {{- range $containerName, $containerValues := $mergedContainers -}}
    {{- $enabled := (include "tc.v1.common.lib.util.enabled" (dict
                    "rootCtx" $rootCtx "objectData" $containerValues
                    "name" $containerName "caller" "Init Container"
                    "key" "initContainers")) -}}

    {{- if eq $enabled "true" -}}

      {{- if not ($containerValues.type) -}}
        {{- fail "InitContainer - Expected non-empty [type]" -}}
      {{- end -}}

      {{- $containerType := tpl $containerValues.type $rootCtx -}}
      {{- if not (mustHas $containerType $types) -}}
        {{- fail (printf "InitContainer - Expected [type] to be one of [%s], but got [%s]" (join ", " $types) $containerType) -}}
      {{- end -}}

      {{- $container := (mustDeepCopy $containerValues) -}}
      {{- $name := printf "%s-%s-%s" (include "tc.v1.common.lib.chart.names.fullname" $rootCtx) $containerType $containerName -}}

      {{- $_ := set $container "name" $name -}}
      {{- $_ := set $container "shortName" $containerName -}}
      {{- $_ := set $container "podShortName" $objectData.shortName -}}
      {{- $_ := set $container "podPrimary" $objectData.primary -}}
      {{- $_ := set $container "podType" $objectData.type -}}

      {{- $restartPolicy := $container.restartPolicy | default "" -}}
      {{- if and $restartPolicy (ne $restartPolicy "Always") -}}
        {{- fail (printf "InitContainer - Expected [restartPolicy] to be [Always], but got [%s]" $restartPolicy) -}}
      {{- end -}}

      {{/* Remove keys that do not apply on init containers */}}
      {{- $_ := set $container "lifecycle" dict -}}
      {{/* Template expects all probes defined, so start from disabled probes */}}
      {{- $probes := dict
        "liveness" (dict "enabled" false)
        "readiness" (dict "enabled" false)
        "startup" (dict "enabled" false)
      -}}
      {{/* Native sidecars (restartPolicy: Always) keep the probes the user set */}}
      {{- if eq $restartPolicy "Always" -}}
        {{- $probes = mustMergeOverwrite $probes ($container.probes | default dict) -}}
      {{- end -}}
      {{- $_ := set $container "probes" $probes -}}

      {{/* Created from the pod.securityContext, used by fixedEnv */}}
      {{- $_ := set $container "calculatedFSGroup" $objectData.podSpec.calculatedFSGroup -}}

      {{/* Append to list of containers based on type */}}
      {{- $tempContainers := (get $initContainers $containerType) -}}
      {{- $_ := set $initContainers $containerType (mustAppend $tempContainers $container) -}}
    {{- end -}}
  {{- end -}}

  {{- if $rootCtx.Release.IsInstall -}}
    {{- range $container := (get $initContainers "install") -}}
      {{- include "tc.v1.common.lib.pod.container" (dict "rootCtx" $rootCtx "objectData" $container) -}}
    {{- end -}}
  {{- end -}}

  {{- if $rootCtx.Release.IsUpgrade -}}
    {{- range $container := (get $initContainers "upgrade") -}}
      {{- include "tc.v1.common.lib.pod.container" (dict "rootCtx" $rootCtx "objectData" $container) -}}
    {{- end -}}
  {{- end -}}

  {{- range $container := (get $initContainers "system") -}}
    {{- include "tc.v1.common.lib.pod.container" (dict "rootCtx" $rootCtx "objectData" $container) -}}
  {{- end -}}

  {{- range $container := (get $initContainers "init") -}}
    {{- include "tc.v1.common.lib.pod.container" (dict "rootCtx" $rootCtx "objectData" $container) -}}
  {{- end -}}

{{- end -}}
