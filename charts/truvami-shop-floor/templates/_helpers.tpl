{{/*
Expand the name of the chart.
*/}}
{{- define "truvami-shop-floor.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "truvami-shop-floor.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "truvami-shop-floor.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "truvami-shop-floor.labels" -}}
helm.sh/chart: {{ include "truvami-shop-floor.chart" . }}
{{ include "truvami-shop-floor.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "truvami-shop-floor.selectorLabels" -}}
app.kubernetes.io/name: {{ include "truvami-shop-floor.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "truvami-shop-floor.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "truvami-shop-floor.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Secret holding BETTER_AUTH_SECRET and KEYCLOAK_CLIENT_SECRET.
*/}}
{{- define "truvami-shop-floor.secretName" -}}
{{- .Values.existingSecret | default (include "truvami-shop-floor.fullname" .) -}}
{{- end }}

{{/*
Key of a secret value in the Secret: the env var name in the chart's own Secret,
the configured key in existingSecret. Takes a dict of "root", "value" (the
existingSecretKeys entry) and "env" (the variable name).
*/}}
{{- define "truvami-shop-floor.secretKey" -}}
{{- if .root.Values.existingSecret -}}
{{- index .root.Values.existingSecretKeys .value -}}
{{- else -}}
{{- .env -}}
{{- end -}}
{{- end }}

{{/*
Public origin of the app (BETTER_AUTH_URL): config.url, or https://<first ingress host>.
*/}}
{{- define "truvami-shop-floor.url" -}}
{{- if .Values.config.url -}}
{{- .Values.config.url | trimSuffix "/" -}}
{{- else if .Values.ingress.hosts -}}
{{- printf "https://%s" (index .Values.ingress.hosts 0).host -}}
{{- end -}}
{{- end }}

{{/*
Guardrails that turn the app's startup checks (lib/env.ts) into template
failures. The app only validates its configuration on the first request, while
/api/health keeps answering, so a broken configuration would otherwise pass the
probes and fail every sign-in.
*/}}
{{- define "truvami-shop-floor.validate" -}}
{{- $url := include "truvami-shop-floor.url" . -}}
{{- if not $url }}
{{- fail "config.url is empty and ingress.hosts has no host; set the public https origin of the app" }}
{{- end }}
{{- range $key, $value := dict "config.url" $url "config.keycloak.issuer" .Values.config.keycloak.issuer }}
{{- if not (hasPrefix "https://" (default "" $value)) }}
{{- fail (printf "%s must be an https URL (the app refuses anything else in production), got %q" $key $value) }}
{{- end }}
{{- end }}
{{- if not (regexMatch "^https?://[^/?#]+" (default "" .Values.config.apiUrl)) }}
{{- fail (printf "config.apiUrl must be an http or https URL, got %q" .Values.config.apiUrl) }}
{{- end }}
{{- if not .Values.config.keycloak.clientId }}
{{- fail "config.keycloak.clientId is required" }}
{{- end }}
{{- $header := .Values.config.clientIp.header | default "" | trim | lower -}}
{{- if and (not $header) (not .Values.config.clientIp.trustedProxies) }}
{{- fail "set config.clientIp.header or config.clientIp.trustedProxies; the app refuses to start without a trustworthy client IP for its login rate limit" }}
{{- end }}
{{- if and $header (not (regexMatch "^[a-z0-9-]+$" $header)) }}
{{- fail (printf "config.clientIp.header must be a header name such as x-real-ip, got %q" .Values.config.clientIp.header) }}
{{- end }}
{{- if and (not .Values.existingSecret) .Values.secrets.betterAuthSecret (lt (len .Values.secrets.betterAuthSecret) 32) }}
{{- fail "secrets.betterAuthSecret must be at least 32 characters (openssl rand -base64 32)" }}
{{- end }}
{{- end }}

{{/*
TCP port of config.apiUrl: the explicit port, else 443 for https and 80 for http.
*/}}
{{- define "truvami-shop-floor.apiPort" -}}
{{- $url := urlParse .Values.config.apiUrl -}}
{{- if regexMatch ":[0-9]+$" $url.host -}}
{{- regexFind "[0-9]+$" $url.host -}}
{{- else if eq $url.scheme "https" -}}
443
{{- else -}}
80
{{- end -}}
{{- end }}
