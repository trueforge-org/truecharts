{{- define "nextcloud.ingressInjector" -}}
  {{- if .Values.ingress.main.enabled -}}
    {{- $injectPaths := list -}}
    {{- if .Values.nextcloud.collabora.enabled -}}
      {{- $injectPaths = mustAppend $injectPaths (include "nextcloud.collabora.ingress" $ | fromYaml) -}}
    {{- end -}}
    {{/* Append more paths here if needed */}}

    {{- range $host := .Values.ingress.main.hosts -}}
      {{- $paths := $host.paths | default list -}}
      {{- $paths = concat $paths $injectPaths -}}
      {{- $_ := set $host "paths" $paths -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- define "nextcloud.collabora.ingress" -}}
path: /collabora/
pathType: Prefix
overrideService:
  name: collabora
  port: {{ .Values.service.collabora.ports.collabora.port }}
{{- end -}}

{{/* Same paths for the main route as for the ingress, plus the CalDAV/CardDAV redirect */}}
{{- define "nextcloud.routeInjector" -}}
  {{- $route := (get (.Values.route | default dict) "main") | default dict -}}
  {{- if and $route.enabled (eq ($route.kind | default "HTTPRoute") "HTTPRoute") -}}
    {{/* Without rules, common sends everything to the primary service. Keep that rule */}}
    {{- $rules := $route.rules | default (list dict) -}}

    {{- $paths := list -}}
    {{- range $rule := $rules -}}
      {{- range $match := $rule.matches -}}
        {{- if and $match.path $match.path.value -}}
          {{- $paths = mustAppend $paths $match.path.value -}}
        {{- end -}}
      {{- end -}}
    {{- end -}}

    {{- if and .Values.nextcloud.collabora.enabled (not (mustHas "/collabora/" $paths)) -}}
      {{- $rules = mustAppend $rules (include "nextcloud.collabora.route" $ | fromYaml) -}}
    {{- end -}}

    {{- if not (or (mustHas "/.well-known/caldav" $paths) (mustHas "/.well-known/carddav" $paths)) -}}
      {{- $rules = mustAppend $rules (include "nextcloud.dav.route" $ | fromYaml) -}}
    {{- end -}}

    {{- $_ := set $route "rules" $rules -}}
  {{- end -}}
{{- end -}}

{{- define "nextcloud.collabora.route" -}}
matches:
  - path:
      type: PathPrefix
      value: /collabora/
backendRefs:
  - targetSelector: collabora
    port: {{ .Values.service.collabora.ports.collabora.port }}
{{- end -}}

{{/* CalDAV/CardDAV discovery, like the nginx snippet and the Traefik middleware of the ingress */}}
{{- define "nextcloud.dav.route" -}}
matches:
  - path:
      type: Exact
      value: /.well-known/caldav
  - path:
      type: Exact
      value: /.well-known/carddav
filters:
  - type: RequestRedirect
    requestRedirect:
      path:
        type: ReplaceFullPath
        replaceFullPath: /remote.php/dav/
      statusCode: 301
{{- end -}}
