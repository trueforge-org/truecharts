{{- define "tc.v1.common.lib.volsync.moversecuritycontext" -}}
  {{- $creds := .creds -}}

  {{- $rootCtx := .rootCtx -}}
  {{- $objectData := .objectData -}}
  {{- $volsyncData := .volsyncData -}}
  {{- $target := get $volsyncData .target -}}

  {{- $sec := dict
      "runAsUser" $rootCtx.Values.securityContext.container.runAsUser
      "runAsGroup" $rootCtx.Values.securityContext.container.runAsGroup
      "fsGroup" $rootCtx.Values.securityContext.pod.fsGroup
  -}}

  {{/* Keys set on the mover replace the chart defaults (nested objects are not merged). No other defaults are added */}}
  {{- with $target.moverSecurityContext -}}
    {{- range $key, $value := (mustDeepCopy .) -}}
      {{- $_ := set $sec $key $value -}}
    {{- end -}}
  {{- end }}

moverSecurityContext:
  {{- toYaml $sec | nindent 2 }}
{{- end -}}
