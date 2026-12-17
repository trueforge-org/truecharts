{{/* Define the configmap */}}
{{- define "forgejo.configmap" -}}
enabled: true
data:
  # Forgejo is a Gitea fork and keeps the GITEA_* environment variables.
  # The rootless image defaults to /var/lib/gitea, so point everything at /data.
  GITEA_APP_INI: "/data/gitea/conf/app.ini"
  GITEA_CUSTOM: "/data/gitea"
  GITEA_WORK_DIR: "/data"
  GITEA_TEMP: "/tmp/forgejo"
  TMPDIR: "/tmp/forgejo"
  GNUPGHOME: {{ .Values.signing.gpgHome | quote }}
  # Consumed by the configure init container (chart-internal, not read by forgejo)
  FORGEJO_ADMIN_USERNAME: {{ .Values.admin.username | quote }}
  FORGEJO_ADMIN_PASSWORD_MODE: {{ .Values.admin.passwordMode | quote }}
  SSH_PORT: {{ .Values.service.ssh.ports.ssh.port | quote }}
  SSH_LISTEN_PORT: {{ .Values.service.ssh.ports.ssh.targetPort | quote }}
{{- end -}}
