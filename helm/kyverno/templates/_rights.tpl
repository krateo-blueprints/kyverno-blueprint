{{- /*
What Kyverno's controllers may do, as one value per controller. It is an annotation of their pods (values.yaml, podAnnotations), so they restart by
themselves when their rights change, and only then: Kyverno checks a policy's rights when the policy changes or its admission controller starts, and a
watch that is open outlives a right that was taken away. Only names, rules and bindings count, not labels or versions.
*/ -}}

{{- /* the workloads Kyverno reads: read-role.yaml */ -}}
{{- define "kyverno-blueprint.workloads" -}}
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: kyverno-blueprint:reports-controller:workloads
  labels:
    rbac.kyverno.io/aggregate-to-reports-controller: "true"
rules:
  - apiGroups: [""]
    resources: [pods, services, services/status]
    verbs: [get, list, watch]
  - apiGroups: [apps]
    resources: [deployments, statefulsets, daemonsets, replicasets]
    verbs: [get, list, watch]
  - apiGroups: [batch]
    resources: [jobs, cronjobs]
    verbs: [get, list, watch]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: kyverno-blueprint:background-controller:workloads
  labels:
    rbac.kyverno.io/aggregate-to-background-controller: "true"
rules:
  - apiGroups: [batch]
    resources: [jobs]
    verbs: [get, list, watch]
{{- end -}}

{{- /* the two roles for policies that a Secret triggers: secret-triggers.yaml */ -}}
{{- define "kyverno-blueprint.secretTriggers" -}}
{{- range list "background" "reports" }}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: kyverno-blueprint:{{ . }}-controller:secret-triggers
  labels:
    rbac.kyverno.io/aggregate-to-{{ . }}-controller: "true"
rules:
  - apiGroups: [""]
    resources: [secrets]
    verbs: [get, list, watch]
{{- end }}
{{- end -}}

{{- /* rightsOf: the roles and bindings of one controller as JSON. Argument: list, Kyverno's own context and the controller's short name. */ -}}
{{- define "kyverno-blueprint.rightsOf" -}}
{{- $top := index . 0 -}}{{- $c := index . 1 -}}{{- $all := list -}}
{{- range list "clusterrole" "clusterrolebinding" "role" "rolebinding" -}}
{{- range splitList "\n---" (include (printf "%s/%s-controller/%s.yaml" $top.Template.BasePath $c .) $top) -}}
{{- $all = append $all (fromYaml .) -}}
{{- end -}}
{{- end -}}
{{- $own := include "kyverno-blueprint.workloads" $top -}}
{{- if ($top.Values.secretTriggers | default dict).enabled -}}{{- $own = printf "%s\n---\n%s" $own (include "kyverno-blueprint.secretTriggers" $top) -}}{{- end -}}
{{- range splitList "\n---" $own -}}
{{- $d := fromYaml . -}}
{{- if hasKey (dig "metadata" "labels" (dict) $d) (printf "rbac.kyverno.io/aggregate-to-%s-controller" $c) -}}{{- $all = append $all $d -}}{{- end -}}
{{- end -}}
{{- $out := list -}}
{{- range $all -}}
{{- if .kind -}}{{- $out = append $out (dict "kind" .kind "name" .metadata.name "rules" .rules "from" .aggregationRule "role" .roleRef "who" .subjects) -}}{{- end -}}
{{- end -}}
{{- toJson $out -}}
{{- end -}}

{{- /* rights: the annotation's value. The admission controller also gets the rights of reports: it is the one that says whether a policy is Ready. */ -}}
{{- define "kyverno-blueprint.rights" -}}
{{- $c := index . 1 -}}
{{- $s := include "kyverno-blueprint.rightsOf" . -}}
{{- if eq $c "admission" -}}{{- $s = printf "%s%s" $s (include "kyverno-blueprint.rightsOf" (list (index . 0) "reports")) -}}{{- end -}}
{{- $s | sha256sum -}}
{{- end -}}
