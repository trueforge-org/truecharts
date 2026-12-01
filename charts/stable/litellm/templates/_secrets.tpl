{{/* Define the litellm secrets */}}
{{- define "litellm.secrets" -}}
enabled: true
data:
  LITELLM_MASTER_KEY: {{ required "litellm.masterKey must be set" .Values.litellm.masterKey | quote }}
  LITELLM_SALT_KEY: {{ required "litellm.saltKey must be set" .Values.litellm.saltKey | quote }}
{{- end -}}
