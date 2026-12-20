{{/* Define the secrets */}}
{{- define "forgejo.secrets" -}}

{{ $DOMAIN := .Values.config.nodeIP | quote -}}
{{ $URL := (printf "http://%s:%v/" .Values.config.nodeIP .Values.service.main.ports.main.port) }}
{{- $pgHost := (.Values.dependencies.postgresql.depconfig.creds.plainhost | trimAll "\"") -}}
{{- $memcachedHost := (printf "%v-memcached-main:11211" (include "tc.v1.common.lib.chart.names.fullname" $)) -}}

{{- if and (.Values.ingress.main.enabled) (gt (len .Values.ingress.main.hosts) 0) -}}
  {{- $DOMAIN = (index .Values.ingress.main.hosts 0).host -}}
  {{- $URL = (printf "https://%s/" (index .Values.ingress.main.hosts 0).host) -}}
{{/* Without an ingress, take the host of the primary route, as common worked it out */}}
{{- else if and (include "tc.v1.common.lib.util.route.primary" $) (ne .Values.chartContext.appHost "127.0.0.1") -}}
  {{- $DOMAIN = .Values.chartContext.appHost -}}
  {{- $URL = (printf "%s/" .Values.chartContext.appUrl) -}}
{{- end -}}

secret:
  enabled: true
  data:
    app.ini: |-
      APP_NAME = {{ .Values.config.APP_NAME }}
      RUN_MODE = {{ .Values.config.RUN_MODE }}

      [cache]
      ADAPTER = memcache
      ENABLED = true
      HOST = {{ $memcachedHost }}
      {{- range $catindex, $catvalue := .Values.customConfig }}
      {{- if eq $catvalue.name "cache" }}
      {{- range $index, $value := $catvalue.keys }}
      {{ $value.name }} = {{ $value.value }}
      {{- end }}
      {{- end }}
      {{- end }}

      [database]
      DB_TYPE = postgres
      HOST = {{ printf "%v:5432" $pgHost }}
      NAME = {{ .Values.dependencies.postgresql.depconfig.postgresqlDatabase }}
      PASSWD = {{ .Values.dependencies.postgresql.depconfig.creds.postgresqlPassword | trimAll "\"" }}
      USER = {{ .Values.dependencies.postgresql.depconfig.postgresqlUsername }}
      {{- range $catindex, $catvalue := .Values.customConfig }}
      {{- if eq $catvalue.name "database" }}
      {{- range $index, $value := $catvalue.keys }}
      {{ $value.name }} = {{ $value.value }}
      {{- end }}
      {{- end }}
      {{- end }}

      [metrics]
      ENABLED = {{ .Values.metrics.main.enabled }}
      {{- range $catindex, $catvalue := .Values.customConfig }}
      {{- if eq $catvalue.name "metrics" }}
      {{- range $index, $value := $catvalue.keys }}
      {{ $value.name }} = {{ $value.value }}
      {{- end }}
      {{- end }}
      {{- end }}

      [repository]
      ROOT = /data/git/repositories
      {{- range $catindex, $catvalue := .Values.customConfig }}
      {{- if eq $catvalue.name "repository" }}
      {{- range $index, $value := $catvalue.keys }}
      {{ $value.name }} = {{ $value.value }}
      {{- end }}
      {{- end }}
      {{- end }}

      [security]
      INSTALL_LOCK = true
      {{- range $catindex, $catvalue := .Values.customConfig }}
      {{- if eq $catvalue.name "security" }}
      {{- range $index, $value := $catvalue.keys }}
      {{ $value.name }} = {{ $value.value }}
      {{- end }}
      {{- end }}
      {{- end }}

      [server]
      ALLOWED_HOST_LIST = {{ .Values.config.ALLOWED_HOST_LIST }}
      APP_DATA_PATH = /data
      DOMAIN = {{ $DOMAIN }}
      ENABLE_PPROF = false
      HTTP_PORT = {{ .Values.service.main.ports.main.targetPort }}
      PROTOCOL = http
      ROOT_URL = {{ $URL }}
      SSH_DOMAIN = {{ $DOMAIN }}
      SSH_LISTEN_PORT = {{ .Values.service.ssh.ports.ssh.targetPort }}
      SSH_PORT = {{ .Values.service.ssh.ports.ssh.port }}
      START_SSH_SERVER = true
      {{- range $catindex, $catvalue := .Values.customConfig }}
      {{- if eq $catvalue.name "server" }}
      {{- range $index, $value := $catvalue.keys }}
      {{ $value.name }} = {{ $value.value }}
      {{- end }}
      {{- end }}
      {{- end }}

      {{- range $catindex, $catvalue := .Values.customConfig }}
      {{- if not (or (eq $catvalue.name "server") (eq $catvalue.name "security") (eq $catvalue.name "repository") (eq $catvalue.name "metrics") (eq $catvalue.name "database") (eq $catvalue.name "cache")) }}
      [{{ $catvalue.name }}]
      {{- range $index, $value := $catvalue.keys }}
      {{ $value.name }} = {{ $value.value }}
      {{- end }}
      {{- end }}
      {{- end }}

init:
  enabled: true
  data:
    init_directory_structure.sh: |-
      #!/usr/bin/env bash

      set -euo pipefail

      set -x

      # Prepare the git home and config directories
      mkdir -p /data/git/.ssh
      chmod -R 700 /data/git/.ssh
      [ ! -d /data/gitea ] && mkdir -p /data/gitea/conf

      # Prepare the temp directory
      mkdir -p "${GITEA_TEMP}"
      chown -Rf {{ .Values.securityContext.container.runAsUser }}:{{ .Values.securityContext.pod.fsGroup }} "${GITEA_TEMP}"
      chmod ug+rwx "${GITEA_TEMP}"

      # Copy the generated app.ini to the writable volume
      cp /etc/forgejo/conf/app.ini /data/gitea/conf/app.ini
      chown -Rf {{ .Values.securityContext.container.runAsUser }}:{{ .Values.securityContext.pod.fsGroup }} "/data"
      chmod a+rwx /data/gitea/conf/app.ini

      # The rootless image expects /var/lib/gitea to exist and be writable
      chown -Rf {{ .Values.securityContext.container.runAsUser }}:{{ .Values.securityContext.pod.fsGroup }} "/var/lib/gitea"

    configure_forgejo.sh: |-
      #!/usr/bin/env bash

      set -euo pipefail

      # Connection retry inspired by https://gist.github.com/dublx/e99ea94858c07d2ca6de
      function test_db_connection() {
        local RETRY=0
        local MAX=30

        echo 'Wait for database to become available...'
        until [ "${RETRY}" -ge "${MAX}" ]; do
          nc -vz -w2 {{ $pgHost }} 5432 && break
          RETRY=$[${RETRY}+1]
          echo "...not ready yet (${RETRY}/${MAX})"
        done

        if [ "${RETRY}" -ge "${MAX}" ]; then
          echo "Database not reachable after '${MAX}' attempts!"
          exit 1
        fi
      }

      test_db_connection

      echo '==== BEGIN FORGEJO MIGRATION ===='

      forgejo migrate

      echo '==== BEGIN FORGEJO CONFIGURATION ===='

      {{- if .Values.admin.enabled }}
      function configure_admin_user() {
        local ADMIN_ID
        # exact match on the username column (strip the table's padding spaces)
        ADMIN_ID=$(forgejo admin user list --admin | awk -F '|' -v u="${FORGEJO_ADMIN_USERNAME}" '{ t = $2; gsub(/ /, "", t); if (t == u) { print $1; exit } }')
        if [[ -z "${ADMIN_ID}" ]]; then
          echo "No admin user '${FORGEJO_ADMIN_USERNAME}' found. Creating now..."
          forgejo admin user create --admin --username "${FORGEJO_ADMIN_USERNAME}" --password "${FORGEJO_ADMIN_PASSWORD}" --email {{ .Values.admin.email | quote }} --must-change-password=false
          echo '...created.'
        else
          {{- if eq .Values.admin.passwordMode "keepUpdated" }}
          echo "Admin account '${FORGEJO_ADMIN_USERNAME}' exists. Syncing password (passwordMode: keepUpdated)..."
          forgejo admin user change-password --username "${FORGEJO_ADMIN_USERNAME}" --password "${FORGEJO_ADMIN_PASSWORD}" --must-change-password=false
          echo '...password sync done.'
          {{- else }}
          echo "Admin account '${FORGEJO_ADMIN_USERNAME}' exists. passwordMode is {{ .Values.admin.passwordMode }}, leaving it untouched."
          {{- end }}
        fi
      }

      configure_admin_user
      {{- end }}

      echo '==== END FORGEJO CONFIGURATION ===='

# The initial admin password. The default is the visible PLACEHOLDERPASSWORD;
# users must replace it with a unique credential before the first start.
# Always created, so the envFrom secretRef in the configure container always resolves.
forgejo-admin:
  enabled: true
  data:
    FORGEJO_ADMIN_PASSWORD: {{ .Values.admin.password | quote }}

{{- end -}}
