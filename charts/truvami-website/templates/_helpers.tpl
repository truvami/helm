{{/*
Expand the name of the chart.
*/}}
{{- define "truvami-website.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "truvami-website.fullname" -}}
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
{{- define "truvami-website.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "truvami-website.labels" -}}
helm.sh/chart: {{ include "truvami-website.chart" . }}
{{ include "truvami-website.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "truvami-website.selectorLabels" -}}
app.kubernetes.io/name: {{ include "truvami-website.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "truvami-website.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "truvami-website.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Lead service: resource name, labels and selector labels. The component label
keeps its selector apart from the other services of this chart.
*/}}
{{- define "truvami-website.leads.fullname" -}}
{{- printf "%s-leads" (include "truvami-website.fullname" . | trunc 57 | trimSuffix "-") }}
{{- end }}

{{- define "truvami-website.leads.labels" -}}
{{ include "truvami-website.labels" . }}
app.kubernetes.io/component: leads
{{- end }}

{{- define "truvami-website.leads.selectorLabels" -}}
{{ include "truvami-website.selectorLabels" . }}
app.kubernetes.io/component: leads
{{- end }}

{{/*
Secret holding the lead service's PIPEDRIVE_API_TOKEN and TURNSTILE_SECRET_KEY.
*/}}
{{- define "truvami-website.leads.secretName" -}}
{{- .Values.leads.existingSecret | default (include "truvami-website.leads.fullname" .) -}}
{{- end }}

{{/*
Key of a lead service secret value: the env var name in the chart's own Secret,
the configured key in leads.existingSecret. Takes a dict of "root", "value" (the
existingSecretKeys entry) and "env" (the variable name).
*/}}
{{- define "truvami-website.leads.secretKey" -}}
{{- if .root.Values.leads.existingSecret -}}
{{- index .root.Values.leads.existingSecretKeys .value -}}
{{- else -}}
{{- .env -}}
{{- end -}}
{{- end }}

{{/*
Guardrails for the lead service configuration.
*/}}
{{- define "truvami-website.leads.validate" -}}
{{- $proxies := .Values.leads.config.trustedProxies | toString -}}
{{- if not (regexMatch "^[0-9]+$" $proxies) }}
{{- fail (printf "leads.config.trustedProxies must be a whole number of proxies (0 or more), got %q" $proxies) }}
{{- end }}
{{- range .Values.leads.config.allowedOrigins }}
{{- if not (regexMatch "^https?://[^/]+$" .) }}
{{- fail (printf "leads.config.allowedOrigins entries are origins (scheme and host, no path or trailing slash), got %q" .) }}
{{- end }}
{{- end }}
{{- end }}
