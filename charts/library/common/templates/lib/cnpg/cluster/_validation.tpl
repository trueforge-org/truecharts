{{- define "tc.v1.common.lib.cnpg.cluster.validation" -}}
  {{- $rootCtx := .rootCtx -}}
  {{- $objectData := .objectData -}}

  {{- $requiredKeys := (list "database" "user" "password") -}}
  {{- range $key := $requiredKeys -}}
    {{- if not (get $objectData $key) -}}
      {{- fail (printf "CNPG - Expected a non-empty [%s] key" $key) -}}
    {{- end -}}
  {{- end -}}

  {{/* Kinda imposibble to happen, as we explicitly set it to string on the spawner */}}
  {{- if not (kindIs "string" $objectData.pgVersion) -}}
    {{/* We must ensure that this is a string, as it is used in image selector that require a string */}}
    {{- fail (printf "CNPG - Expected [pgVersion] to be a string, but got [%s]" (kindOf $objectData.pgVersion)) -}}
  {{- end -}}

  {{- $validVersions := (list "15" "16" "17" "18" "19") -}}
  {{- if not (mustHas $objectData.pgVersion $validVersions) -}}
    {{- fail (printf "CNPG - Expected [pgVersion] to be one of [%s], but got [%s]" (join ", " $validVersions) $objectData.pgVersion) -}}
  {{- end -}}


  {{- if (hasKey $objectData "instances") -}}
    {{- if lt ($objectData.instances | int) 1 -}}
      {{- fail (printf "CNPG - Expected [instances] to be greater than 0, but got [%d]" ($objectData.instances | int)) -}}
    {{- end -}}
  {{- end -}}



  {{- if and (eq $objectData.type "vectors") (ge ($objectData.pgVersion | int) 18) -}}
    {{- fail (printf "CNPG Cluster - type [vectors] is not available for pgVersion [%s]; pgvecto.rs has been superseded by VectorChord, use type [vectorchord] instead" $objectData.pgVersion) -}}
  {{- end -}}

  {{- with $objectData.cluster.extensions -}}
    {{- if lt ($objectData.pgVersion | int) 18 -}}
      {{- fail "CNPG Cluster - Expected [cluster.extensions] to use PostgreSQL 18 or later" -}}
    {{- end -}}
    {{- $names := dict -}}
    {{- range $extension := . -}}
      {{- if and (eq $objectData.type "vectorchord") (eq $extension.name "vchord") -}}
        {{- if ge ($objectData.pgVersion | int) 19 -}}
          {{- fail "CNPG Cluster - [type: vectorchord] already provides [vchord], omit it from [cluster.extensions]" -}}
        {{- else if not $objectData.cluster.imageName -}}
          {{- fail "CNPG Cluster - Mounting [vchord] on PostgreSQL 18 with [type: vectorchord] requires a custom [cluster.imageName] without bundled VectorChord" -}}
        {{- end -}}
      {{- end -}}
      {{- $volume := replace "_" "-" $extension.name -}}
      {{- if hasKey $names $volume -}}
        {{- fail (printf "CNPG Cluster - Expected unique volume names in [cluster.extensions], but got [%s] more than once" $volume) -}}
      {{- end -}}
      {{- $_ := set $names $volume true -}}
    {{- end -}}
  {{- end -}}

  {{/* [mode] selects the bootstrap code path */}}
  {{- with $objectData.mode -}}
    {{- $validModes := (list "standalone" "recovery") -}}
    {{- $mode := tpl (toString .) $rootCtx -}}
    {{- if not (mustHas $mode $validModes) -}}
      {{- fail (printf "CNPG - Expected [mode] to be one of [%s], but got [%s]" (join ", " $validModes) $mode) -}}
    {{- end -}}
  {{- end -}}

  {{- if (hasKey $objectData "cluster") -}}


    {{- with $objectData.cluster.primaryUpdateMethod -}}
      {{- $validMethods := (list "switchover" "restart") -}}
      {{- if not (mustHas . $validMethods) -}}
        {{- fail (printf "CNPG Cluster - Expected [cluster.primaryUpdateMethod] to be one of [%s], but got [%s]" (join ", " $validMethods) .) -}}
      {{- end -}}
    {{- end -}}

    {{- if (hasKey $objectData.cluster "initdb") -}}
      {{- with $objectData.cluster.initdb.walSegmentSize -}}
        {{- if or (lt (. | int) 1) (gt (. | int) 1024) -}}
          {{- fail (printf "CNPG Cluster - Expected [cluster.initdb.walSegmentSize] to be between 1 and 1024, but got [%d]" (. | int)) -}}
        {{- end -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}

  {{- if eq $objectData.mode "recovery" -}}
    {{- if not $objectData.recovery -}}
      {{- fail "CNPG Recovery - Expected a non-empty [recovery] key" -}}
    {{- end -}}

    {{- $validMethods := (list "object_store") -}}
    {{- $recoveryMethod := tpl (toString ($objectData.recovery.method | default "")) $rootCtx -}}
    {{- if not (mustHas $recoveryMethod $validMethods) -}}
      {{- fail (printf "CNPG Recovery - Expected [recovery.method] to be one of [%s], but got [%s]" (join ", " $validMethods) $recoveryMethod) -}}
    {{- end -}}
  {{- end -}}



  {{/* [servername] used to be documented but never read. Do not start honoring it, as that would silently change the archive path */}}
  {{- if and $objectData.recovery $objectData.recovery.servername -}}
    {{- fail "CNPG Recovery - [recovery.servername] is not supported, use [recovery.serverName] instead. Note that the previous value was never applied" -}}
  {{- end -}}
  {{- if and $objectData.backups $objectData.backups.servername -}}
    {{- fail "CNPG Backup - [backups.servername] is not supported, use [backups.serverName] instead. Note that the previous value was never applied" -}}
  {{- end -}}

  {{- if (hasKey $objectData "backups") -}}
    {{- if $objectData.backups.enabled -}}
      {{- with $objectData.backups.target -}}
        {{- $validTargets := (list "primary" "prefer-standby") -}}
        {{- if not (mustHas . $validTargets) -}}
          {{- fail (printf "CNPG Backup - Expected [backups.target] to be one of [%s], but got [%s]" (join ", " $validTargets) .) -}}
        {{- end -}}
      {{- end -}}

      {{- with $objectData.backups.retentionPolicy -}}
        {{- $regexPolicy := "^[1-9][0-9]*[dwm]$" -}} {{/* Copied from upstream */}}
        {{- if not (mustRegexMatch $regexPolicy .) -}}
          {{- fail (printf "CNPG Backup - Expected [backups.retentionPolicy] to match regex [%s], got [%s]" $regexPolicy .) -}}
        {{- end -}}
      {{- end -}}

      {{- $skipEmptyWalArchiveCheck := $rootCtx.Values.global.fallbackDefaults.cnpg.skipEmptyWalArchiveCheck -}}
      {{- if and $objectData.cluster (kindIs "bool" $objectData.cluster.skipEmptyWalArchiveCheck) -}}
        {{- $skipEmptyWalArchiveCheck = $objectData.cluster.skipEmptyWalArchiveCheck -}}
      {{- end -}}

      {{/* With the check on, CloudNativePG would never start archiving to the archive it recovered from, so fail early.
      Only recovering from an object store reads an archive, and missing credentials are reported by the secret spawner */}}
      {{- if and (not $skipEmptyWalArchiveCheck) (eq $objectData.mode "recovery") (eq $objectData.recovery.method "object_store") $objectData.backups.credentials $objectData.recovery.credentials -}}
        {{- $backupStore := include "tc.v1.common.lib.cnpg.cluster.barmanObjectStoreConfig.getData" (dict "rootCtx" $rootCtx "objectData" $objectData "type" "backup") | fromYaml -}}
        {{- $recoveryStore := include "tc.v1.common.lib.cnpg.cluster.barmanObjectStoreConfig.getData" (dict "rootCtx" $rootCtx "objectData" $objectData "type" "recovery") | fromYaml -}}

        {{/* The same server name is fine, as long as it is on a different location */}}
        {{- if and (eq $backupStore.serverName $recoveryStore.serverName) (eq $backupStore.destinationPath $recoveryStore.destinationPath) (eq $backupStore.creds.url $recoveryStore.creds.url) -}}
          {{- if $objectData.backups.serverName -}}
            {{- fail (printf "CNPG Backup/Recovery - [backups.serverName] and [backups.revision] cannot match [recovery.serverName] and [recovery.revision] when in recovery mode and backup is enabled, for CNPG cluster [%s]" $objectData.clusterName) -}}
          {{- else -}}
            {{- fail (printf "CNPG Backup/Recovery - [backups.revision] cannot match [recovery.revision] when in recovery mode and backup is enabled, for CNPG cluster [%s]" $objectData.clusterName) -}}
          {{- end -}}
        {{- end -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}

  {{/* Clusters without backups or object store recovery do not need the plugin */}}
  {{- $backups := $objectData.backups | default dict -}}
  {{- if or $backups.enabled (eq $objectData.mode "recovery") -}}
    {{- $pluginAPI := include "tc.v1.common.lib.cnpg.barman.pluginAPI" . -}}
    {{- if not ($rootCtx.Capabilities.APIVersions.Has $pluginAPI) -}}
      {{- fail (printf "CNPG - Backups and recovery need the Barman Cloud plugin, but API [%s] was not found, for CNPG cluster [%s]. Install the plugin in the namespace of the CloudNativePG operator. When rendering without access to a cluster, pass [--api-versions %s]" $pluginAPI $objectData.clusterName $pluginAPI) -}}
    {{- end -}}
  {{- end -}}

{{- end -}}
