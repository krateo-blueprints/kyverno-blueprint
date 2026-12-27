{{- /*
Kyverno's own helper, replaced (a template of the parent chart wins over one of the same name in a dependency). Its clean-up at deletion
looks for Deployments labelled app.kubernetes.io/part-of=kyverno, and the label is this name, so a new installation is called "kyverno",
whatever the release is called. The label is also part of the Deployments' selector, which Kubernetes never changes: an installation that
exists keeps the name it has, so it can be updated. Any one of its four Deployments or its Service is enough to recognise it. They are
looked up once per render; if they can't be read, the render fails. `helm template` sees no cluster: "kyverno", or kyverno.fullnameOverride.
*/ -}}
{{- define "kyverno.upstreamFullname" -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}{{- .Release.Name | trunc 63 | trimSuffix "-" -}}{{- else -}}{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}{{- end -}}
{{- end -}}
{{- define "kyverno.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else if ne .Chart.Name "kyverno" -}}
{{- /* the dependency's own parts (crds and so on): as Kyverno names them */ -}}
{{- include "kyverno.upstreamFullname" . -}}
{{- else -}}
{{- if not (hasKey .Values "installedName") -}}
{{- $ns := include "kyverno.namespace" . | trim -}}
{{- $found := "" -}}
{{- range list "admission" "background" "cleanup" "reports" -}}
{{- if not $found -}}
{{- $l := dig "spec" "selector" "matchLabels" (dict) (lookup "apps/v1" "Deployment" $ns (printf "kyverno-%s-controller" .) | default dict) -}}
{{- if eq (index $l "app.kubernetes.io/instance" | default "") $.Release.Name -}}{{- $found = index $l "app.kubernetes.io/part-of" | default "" -}}{{- end -}}
{{- end -}}
{{- end -}}
{{- if not $found -}}
{{- $old := include "kyverno.upstreamFullname" . -}}
{{- $l := dig "metadata" "labels" (dict) (lookup "v1" "Service" $ns (printf "%s-svc" $old) | default dict) -}}
{{- if eq (index $l "app.kubernetes.io/instance" | default "") .Release.Name -}}{{- $found = $old -}}{{- end -}}
{{- end -}}
{{- $_ := set .Values "installedName" ($found | default "kyverno") -}}
{{- end -}}
{{- .Values.installedName -}}
{{- end -}}
{{- end -}}
