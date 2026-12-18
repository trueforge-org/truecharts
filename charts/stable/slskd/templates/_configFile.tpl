{{- define "slskd.config.configmap" -}}
{{- if not .Values.configFile.existingConfigMap -}}
config:
  enabled: true
  data:
    {{ .Values.configFile.name }}: |
      {{- .Values.configFile.value | nindent 6 }}
{{- end -}}
{{- end -}}

{{- define "slskd.config.persistence" -}}
config:
  enabled: true
  type: configmap
  mountPath: "/config"
  objectName: {{ .Values.configFile.existingConfigMap | default "config" }}
  expandObjectName: {{ empty .Values.configFile.existingConfigMap }}
  optional: false
{{- end -}}

{{- define "slskd.config.env" -}}
SLSKD_CONFIG: {{ printf "/config/%s" .Values.configFile.name }}
{{- end -}}
