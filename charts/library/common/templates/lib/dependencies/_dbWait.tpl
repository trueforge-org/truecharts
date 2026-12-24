{{- define "tc.v1.common.lib.deps.wait" -}}
  {{- $valkeyEnabled := false -}}
  {{- $valkey := get (.Values.dependencies | default dict) "valkey" -}}
  {{- if kindIs "map" $valkey -}}
    {{- $valkeyEnabled = eq (include "tc.v1.common.lib.util.enabled" (dict
                    "rootCtx" $ "objectData" $valkey
                    "name" "valkey" "caller" "Dependencies"
                    "key" "dependencies")) "true" -}}
  {{- end -}}

  {{- if $valkeyEnabled -}}
    {{- $container := include "tc.v1.common.lib.deps.wait.valkey" $ | fromYaml -}}
    {{- include "tc.v1.common.lib.deps.wait.add" (dict "rootCtx" $ "name" "valkey-wait" "container" $container) -}}

  {{- end -}}

  {{- $mariadbEnabled := false -}}
  {{- $mariadb := get (.Values.dependencies | default dict) "mariadb" -}}
  {{- if kindIs "map" $mariadb -}}
    {{- $mariadbEnabled = eq (include "tc.v1.common.lib.util.enabled" (dict
                    "rootCtx" $ "objectData" $mariadb
                    "name" "mariadb" "caller" "Dependencies"
                    "key" "dependencies")) "true" -}}
  {{- end -}}

  {{- if $mariadbEnabled -}}
    {{- $container := include "tc.v1.common.lib.deps.wait.mariadb" $ | fromYaml -}}
    {{- include "tc.v1.common.lib.deps.wait.add" (dict "rootCtx" $ "name" "mariadb-wait" "container" $container) -}}
  {{- end -}}

  {{- $postgresqlEnabled := false -}}
  {{- $postgresql := get (.Values.dependencies | default dict) "postgresql" -}}
  {{- if kindIs "map" $postgresql -}}
    {{- $postgresqlEnabled = eq (include "tc.v1.common.lib.util.enabled" (dict
                    "rootCtx" $ "objectData" $postgresql
                    "name" "postgresql" "caller" "Dependencies"
                    "key" "dependencies")) "true" -}}
  {{- end -}}

  {{- if $postgresqlEnabled -}}
    {{- $container := include "tc.v1.common.lib.deps.wait.postgresql" (dict "rootCtx" $) | fromYaml -}}
    {{- $wait := dict "rootCtx" $ "name" "postgresql-wait" "container" $container -}}
    {{- if eq (include "tc.v1.common.lib.dependencies.mode" (dict "objectData" $postgresql "depName" "postgresql")) "operator" -}}
      {{- with (include "tc.v1.common.lib.cnpg.cluster.vectorchordImage" (dict "rootCtx" $) | fromJson) -}}
        {{- $auth := include "tc.v1.common.lib.deps.wait.postgresql" (dict "rootCtx" $ "vchord" .) | fromYaml -}}
        {{- $_ := set $wait "authenticated" $auth -}}
      {{- end -}}
    {{- end -}}
    {{- include "tc.v1.common.lib.deps.wait.add" $wait -}}
  {{- end -}}

  {{- $mongodbEnabled := false -}}
  {{- $mongodb := get (.Values.dependencies | default dict) "mongodb" -}}
  {{- if kindIs "map" $mongodb -}}
    {{- $mongodbEnabled = eq (include "tc.v1.common.lib.util.enabled" (dict
                    "rootCtx" $ "objectData" $mongodb
                    "name" "mongodb" "caller" "Dependencies"
                    "key" "dependencies")) "true" -}}
  {{- end -}}

  {{- if $mongodbEnabled -}}
    {{- $container := include "tc.v1.common.lib.deps.wait.mongodb" $ | fromYaml -}}
    {{- include "tc.v1.common.lib.deps.wait.add" (dict "rootCtx" $ "name" "mongodb-wait" "container" $container) -}}
  {{- end -}}

  {{- $clickhouseEnabled := false -}}
  {{- $clickhouse := get (.Values.dependencies | default dict) "clickhouse" -}}
  {{- if kindIs "map" $clickhouse -}}
    {{- $clickhouseEnabled = eq (include "tc.v1.common.lib.util.enabled" (dict
                    "rootCtx" $ "objectData" $clickhouse
                    "name" "clickhouse" "caller" "Dependencies"
                    "key" "dependencies")) "true" -}}
  {{- end -}}

  {{- if $clickhouseEnabled -}}
    {{- $container := include "tc.v1.common.lib.deps.wait.clickhouse" $ | fromYaml -}}
    {{- include "tc.v1.common.lib.deps.wait.add" (dict "rootCtx" $ "name" "clickhouse-wait" "container" $container) -}}
  {{- end -}}
{{- end -}}

{{/* Adds a wait init container to all workloads that wait for the dependencies */}}
{{/* Workloads with [dbWait: false] (eg the workloads of a dependency) are skipped */}}
{{- define "tc.v1.common.lib.deps.wait.add" -}}
  {{- $rootCtx := .rootCtx -}}
  {{- $name := .name -}}
  {{- $container := .container -}}

  {{- if $container -}}
    {{- range $wlName, $workload := $rootCtx.Values.workload -}}
      {{- if not (kindIs "map" $workload) -}}{{- continue -}}{{- end -}}

      {{- $dbWait := true -}}
      {{- if hasKey $workload "dbWait" -}}
        {{- $dbWait = $workload.dbWait -}}
        {{- if kindIs "string" $dbWait -}}
          {{- $dbWait = (tpl $dbWait $rootCtx) -}}
        {{- end -}}
        {{- $dbWait = (ne (toString $dbWait) "false") -}}
      {{- end -}}
      {{- if not $dbWait -}}{{- continue -}}{{- end -}}

      {{- if not (kindIs "map" $workload.podSpec) -}}
        {{- $_ := set $workload "podSpec" dict -}}
      {{- end -}}
      {{- if not (kindIs "map" $workload.podSpec.initContainers) -}}
        {{- $_ := set $workload.podSpec "initContainers" dict -}}
      {{- end -}}
      {{- $wait := $container -}}
      {{/* Only pass a password to a pod that already consumes the same Secret key. */}}
      {{- with $.authenticated -}}
        {{- $password := .env.PGPASSWORD.secretKeyRef -}}
        {{- range $app := $workload.podSpec.containers -}}
          {{- range $entry := $app.env -}}
            {{- if and (kindIs "map" $entry) $entry.secretKeyRef -}}
              {{- $ref := $entry.secretKeyRef -}}
              {{- if and (eq $ref.key $password.key) (eq (tpl $ref.name $rootCtx) $password.name) -}}
                {{- $wait = $.authenticated -}}
              {{- end -}}
            {{- end -}}
          {{- end -}}
        {{- end -}}
      {{- end -}}
      {{- $_ := set $workload.podSpec.initContainers $name (mustDeepCopy $wait) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- define "tc.v1.common.lib.deps.wait.valkey" -}}
{{- $service := (include "tc.v1.common.lib.dependencies.primaryService" (dict "rootCtx" $ "depName" "valkey")) -}}
{{- if not $service -}}
  {{- fail "Dependencies - Expected dependency [valkey] to have an enabled primary service" -}}
{{- end -}}
{{- $service = $service | fromJson -}}
enabled: true
type: system
imageSelector: valkeyClientImage
securityContext:
  runAsUser: 568
  runAsGroup: 568
  readOnlyRootFilesystem: true
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  privileged: false
  seccompProfile:
    type: RuntimeDefault
  capabilities:
    add: []
    drop:
      - ALL
resources:
  excludeExtra: true
  requests:
    cpu: 10m
    memory: 50Mi
  limits:
    cpu: 500m
    memory: 512Mi
env:
  VALKEY_HOST: {{ $service.name | quote }}
  VALKEY_PORT: {{ $service.port | default 6379 | quote }}
  VALKEY_PASSWORD:
    secretKeyRef:
      expandObjectName: false
      name: '{{ printf "%s-%s" .Release.Name "valkeycreds" }}'
      key: valkey-password
command:
  - "/bin/sh"
  - "-c"
  - |
    /bin/bash <<'EOF'
    echo "Executing Valkey wait..."
    [[ -n "$VALKEY_PASSWORD" ]] && export REDISCLI_AUTH="$VALKEY_PASSWORD";
    export LIVE=false;
    until "$LIVE";
    do
      response=$(
          timeout -s 3 2 \
          valkey-cli \
            -h "$VALKEY_HOST" \
            -p "$VALKEY_PORT" \
            ping
        )
      # NOAUTH is a response too, this only waits for the server and has no password
      if [ "$response" == "PONG" ] || [ "$response" == "LOADING Valkey is loading the dataset in memory" ] || [[ "$response" == NOAUTH* ]]; then
        LIVE=true
        echo "$response"
        echo "Valkey Responded, ending initcontainer and starting main container(s)..."
      else
        echo "$response"
        echo "Valkey not responding... Sleeping for 10 sec..."
        sleep 10
      fi;
    done
    EOF
{{- end -}}

{{- define "tc.v1.common.lib.deps.wait.mariadb" -}}
{{- $service := (include "tc.v1.common.lib.dependencies.primaryService" (dict "rootCtx" $ "depName" "mariadb")) -}}
{{- if not $service -}}
  {{- fail "Dependencies - Expected dependency [mariadb] to have an enabled primary service" -}}
{{- end -}}
{{- $service = $service | fromJson -}}
enabled: true
type: system
imageSelector: mariadbClientImage
securityContext:
  runAsUser: 568
  runAsGroup: 568
  readOnlyRootFilesystem: true
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  privileged: false
  seccompProfile:
    type: RuntimeDefault
  capabilities:
    add: []
    drop:
      - ALL
resources:
  excludeExtra: true
  requests:
    cpu: 10m
    memory: 50Mi
  limits:
    cpu: 500m
    memory: 512Mi
env:
  MARIADB_HOST: {{ $service.name | quote }}
  MARIADB_PORT: {{ $service.port | default 3306 | quote }}
  {{/* mysqladmin reads the password from the environment, it does not end up in the process list */}}
  MYSQL_PWD:
    secretKeyRef:
      expandObjectName: false
      name: '{{ printf "%s-%s" .Release.Name "mariadbcreds" }}'
      key: mariadb-root-password
command:
  - "/bin/sh"
  - "-c"
  - |
    /bin/bash <<'EOF'
    echo "Executing MariaDB wait..."
    until
      mysqladmin -uroot -h"${MARIADB_HOST}" -P"${MARIADB_PORT}" ping \
      && mysqladmin -uroot -h"${MARIADB_HOST}" -P"${MARIADB_PORT}" status;
      do sleep 2;
    done
    EOF
{{- end -}}

{{- define "tc.v1.common.lib.deps.wait.mongodb" -}}
{{- $service := (include "tc.v1.common.lib.dependencies.primaryService" (dict "rootCtx" $ "depName" "mongodb")) -}}
{{- if not $service -}}
  {{- fail "Dependencies - Expected dependency [mongodb] to have an enabled primary service" -}}
{{- end -}}
{{- $service = $service | fromJson -}}
enabled: true
type: system
imageSelector: mongodbClientImage
securityContext:
  runAsUser: 568
  runAsGroup: 568
  readOnlyRootFilesystem: true
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  privileged: false
  seccompProfile:
    type: RuntimeDefault
  capabilities:
    add: []
    drop:
      - ALL
resources:
  excludeExtra: true
  requests:
    cpu: 10m
    memory: 50Mi
  limits:
    cpu: 500m
    memory: 512Mi
env:
  MONGODB_HOST: {{ $service.name | quote }}
  MONGODB_PORT: {{ $service.port | default 27017 | quote }}
  MONGODB_DATABASE: "{{ .Values.dependencies.mongodb.depconfig.mongodbDatabase }}"
command:
  - "/bin/sh"
  - "-c"
  - |
    /bin/bash <<'EOF'
    echo "Executing MongoDB wait..."
    until
      HOME=/config && echo "db.runCommand(\"ping\")" | mongosh --host ${MONGODB_HOST} --port ${MONGODB_PORT} ${MONGODB_DATABASE} --quiet;
      do sleep 2;
    done
    EOF
{{- end -}}

{{- define "tc.v1.common.lib.deps.wait.clickhouse" -}}
{{- $service := (include "tc.v1.common.lib.dependencies.primaryService" (dict "rootCtx" $ "depName" "clickhouse")) -}}
{{- if not $service -}}
  {{- fail "Dependencies - Expected dependency [clickhouse] to have an enabled primary service" -}}
{{- end -}}
{{- $service = $service | fromJson -}}
enabled: true
type: system
imageSelector: ubuntuImage
securityContext:
  runAsUser: 568
  runAsGroup: 568
  readOnlyRootFilesystem: true
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  privileged: false
  seccompProfile:
    type: RuntimeDefault
  capabilities:
    add: []
    drop:
      - ALL
resources:
  excludeExtra: true
  requests:
    cpu: 10m
    memory: 50Mi
  limits:
    cpu: 500m
    memory: 512Mi
env:
  CLICKHOUSE_HOST: {{ $service.name | quote }}
  CLICKHOUSE_PORT: {{ $service.port | default 8123 | quote }}
command:
  - "/bin/sh"
  - "-c"
  - |
    echo "Executing ClickHouse wait..."
    until wget --quiet --tries=1 --timeout=5 --spider "http://${CLICKHOUSE_HOST}:${CLICKHOUSE_PORT}/ping"; do
      echo "ClickHouse - no response. Sleeping 2 seconds..."
      sleep 2
    done
    echo "ClickHouse - accepting connections"
{{- end -}}

{{/* The wait container for PostgreSQL, shared by the CNPG clusters and the postgresql dependency */}}
{{/* Call this template:
{{ include "tc.v1.common.lib.deps.wait.postgres" (dict "script" $script) }}
script: The shell script that waits for the databases, see [cnpg.wait.script].
env: The (string) environment variables used by the script.
passwordSecret: Optional Secret containing the application password for the read-only extension check.
*/}}
{{- define "tc.v1.common.lib.deps.wait.postgres" -}}
enabled: true
type: system
imageSelector: postgresClientImage
securityContext:
  runAsUser: 568
  runAsGroup: 568
  readOnlyRootFilesystem: true
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  privileged: false
  seccompProfile:
    type: RuntimeDefault
  capabilities:
    add: []
    drop:
      - ALL
resources:
  excludeExtra: true
  requests:
    cpu: 10m
    memory: 50Mi
  limits:
    cpu: 500m
    memory: 512Mi
{{- with .env }}
env:
  {{- range $k, $v := . }}
  {{ $k }}: {{ $v | quote }}
  {{- end }}
  {{- with $.passwordSecret }}
  PGPASSWORD:
    secretKeyRef:
      expandObjectName: false
      name: {{ . | quote }}
      key: postgresql-password
  {{- end }}
{{- end }}
command:
  - "/bin/sh"
  - "-c"
  - |
    /bin/sh <<'EOF'
{{- .script | nindent 4 }}
    EOF
{{- end -}}

{{/* The wait init container of the postgresql dependency, the same for both modes */}}
{{/* The host and port come from the primary service, like for the other dependencies */}}
{{/* operator additionally waits on the rw service of the CNPG cluster itself, as the primary service is the one of the pooler when enabled */}}
{{/* Call this template:
{{ include "tc.v1.common.lib.deps.wait.postgresql" (dict "rootCtx" $ "vchord" $image) }}
rootCtx: The root context of the chart.
vchord: Optional managed extension image for the authenticated wait.
*/}}
{{- define "tc.v1.common.lib.deps.wait.postgresql" -}}
  {{- $dep := get (.rootCtx.Values.dependencies | default dict) "postgresql" -}}
  {{- $depconfig := $dep.depconfig | default dict -}}
  {{- $service := (include "tc.v1.common.lib.dependencies.primaryService" (dict "rootCtx" .rootCtx "depName" "postgresql")) -}}
  {{- if not $service -}}
    {{- fail "Dependencies - Expected dependency [postgresql] to have an enabled primary service" -}}
  {{- end -}}
  {{- $service = $service | fromJson -}}
  {{- $operator := eq (include "tc.v1.common.lib.dependencies.mode" (dict "objectData" $dep "depName" "postgresql")) "operator" -}}

  {{/* The values are passed as environment variables and quoted in the script */}}
  {{- $env := dict "PGUSER" $depconfig.postgresqlUsername "PGDATABASE" $depconfig.postgresqlDatabase -}}
  {{- $lines := list "echo \"Executing DB waits...\"" -}}
  {{- $targets := list -}}
  {{- if $operator -}}
    {{/* Wait RW CNPG */}}
    {{- $targets = mustAppend $targets (dict "url" $service.nameCluster "on" "CNPG RW") -}}

    {{- if ne $service.name $service.nameCluster -}}
      {{/* Wait RW Pooler */}}
      {{- $targets = mustAppend $targets (dict "url" $service.name "on" "CNPG Pooler RW") -}}

      {{/* Wait RO Pooler */}}
      {{- if $service.nameRO -}}
        {{- $targets = mustAppend $targets (dict "url" $service.nameRO "on" "CNPG Pooler RO") -}}
      {{- end -}}
    {{- end -}}
  {{- else -}}
    {{- $targets = mustAppend $targets (dict "url" $service.name "port" $service.port "on" "PostgreSQL") -}}
  {{- end -}}
  {{- range $idx, $target := $targets -}}
    {{- $_ := set $env (printf "PGWAIT_HOST_%d" $idx) $target.url -}}
    {{- if $target.port -}}
      {{- $_ := set $env (printf "PGWAIT_PORT_%d" $idx) (toString $target.port) -}}
    {{- end -}}
    {{- $lines = append $lines (include "cnpg.wait.script" (dict "idx" $idx "hasPort" (ternary true false (not (not $target.port))) "on" $target.on)) -}}
  {{- end -}}
  {{- $passwordSecret := "" -}}
  {{- with .vchord -}}
    {{/* The version changes the pod template so clients restart after an extension upgrade. */}}
    {{- $_ := set $env "VCHORD_VERSION" (first (splitList "-" .tag)) -}}
    {{- $passwordSecret = printf "%s-postgresqlcreds" $.rootCtx.Release.Name -}}
    {{- $lines = append $lines (include "tc.v1.common.lib.deps.wait.vectorchord" $.rootCtx) -}}
  {{- end -}}
  {{- $lines = append $lines "echo \"Done executing DB waits...\"" -}}

  {{- include "tc.v1.common.lib.deps.wait.postgres" (dict "script" (join "\n" $lines) "env" $env "passwordSecret" $passwordSecret) -}}
{{- end -}}

{{/* Wait for the new primary before the application runs its own extension migrations. */}}
{{/* Call this template:
{{ include "tc.v1.common.lib.deps.wait.vectorchord" $ }}
The first wait target is the direct CNPG read-write service, even with a pooler.
*/}}
{{- define "tc.v1.common.lib.deps.wait.vectorchord" -}}
echo "Waiting for VectorChord $VCHORD_VERSION on the PostgreSQL primary"
until result=$(PGCONNECT_TIMEOUT=5 psql -X -w -qAt -v ON_ERROR_STOP=1 -h "$PGWAIT_HOST_0" -c "
  SELECT CASE
    WHEN d.datcollversion <> pg_database_collation_actual_version(d.oid) THEN 'collation mismatch'
    WHEN e.installed_version = e.default_version THEN 'ready'
    WHEN NOT r.rolsuper THEN 'extension upgrade requires a superuser'
    WHEN e.installed_version IS NULL THEN 'ready'
    WHEN EXISTS (
      SELECT FROM pg_extension_update_paths('vchord')
      WHERE source = e.installed_version AND target = e.default_version AND path IS NOT NULL
    ) THEN 'ready'
    ELSE 'no extension upgrade path'
  END
  FROM pg_catalog.pg_available_extensions e, pg_catalog.pg_database d, pg_catalog.pg_roles r
  WHERE e.name = 'vchord' AND e.default_version = '$VCHORD_VERSION'
    AND d.datname = current_database() AND r.rolname = current_user AND NOT pg_is_in_recovery()
") && [ -n "$result" ]; do
  sleep 5
done
if [ "$result" != ready ]; then
  echo "VectorChord $VCHORD_VERSION preflight failed: $result" >&2
  exit 1
fi
{{- end -}}

{{/* The wait script of a single PostgreSQL service, [hasPort] is optional. Host and port are read from the environment */}}
{{- define "cnpg.wait.script" -}}
  {{- $idx := .idx -}}
  {{- $on := .on -}}
echo "Testing Database availability on [{{ $on }}]"
until
  echo "Testing database on host: [${PGWAIT_HOST_{{ $idx }}}]"
  pg_isready -U "$PGUSER" -d "$PGDATABASE" -h "$PGWAIT_HOST_{{ $idx }}"{{ if .hasPort }} -p "$PGWAIT_PORT_{{ $idx }}"{{ end }}
  do sleep 5
done
echo "Database available on host: [${PGWAIT_HOST_{{ $idx }}}]"
{{- end -}}
