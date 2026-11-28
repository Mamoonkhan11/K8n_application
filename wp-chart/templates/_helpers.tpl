{{/*
Expand the name of the chart.
*/}}
{{- define "wp-chart.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Build a DNS-1123 compliant resource name prefixed with .Release.Name.
Usage: {{ include "wp-chart.resourceName" (dict "release" .Release.Name "suffix" "mysql") }}
*/}}
{{- define "wp-chart.resourceName" -}}
{{- printf "%s-%s" .release .suffix | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Chart label value.
*/}}
{{- define "wp-chart.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels applied to all resources.
*/}}
{{- define "wp-chart.labels" -}}
helm.sh/chart: {{ include "wp-chart.chart" . }}
app.kubernetes.io/name: {{ include "wp-chart.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels for MySQL (kept stable for safe helm upgrades).
*/}}
{{- define "wp-chart.mysqlSelectorLabels" -}}
app.kubernetes.io/name: {{ include "wp-chart.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
tier: mysql
{{- end }}

{{/*
Selector labels for WordPress (kept stable for safe helm upgrades).
*/}}
{{- define "wp-chart.wordpressSelectorLabels" -}}
app.kubernetes.io/name: {{ include "wp-chart.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
tier: frontend
{{- end }}

{{/*
Name of the ServiceAccount to use.
*/}}
{{- define "wp-chart.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "wp-chart.resourceName" (dict "release" .Release.Name "suffix" "wp")) .Values.serviceAccount.name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Name of the database Secret to use.
*/}}
{{- define "wp-chart.secretName" -}}
{{- if .Values.database.existingSecret }}
{{- .Values.database.existingSecret }}
{{- else }}
{{- include "wp-chart.resourceName" (dict "release" .Release.Name "suffix" "wordpress-mysql-secret") }}
{{- end }}
{{- end }}
