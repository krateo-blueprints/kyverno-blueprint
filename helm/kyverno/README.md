# Kyverno

Installs [Kyverno](https://kyverno.io/), which checks, changes and creates Kubernetes objects according to your policies. Install it once per cluster,
**in the namespace `kyverno`**: in another one, deleting it leaves its cluster-wide webhooks behind. It brings no policies.

## What must exist first
Nothing.

## What Kyverno may read
Kyverno's controllers have a read role of their own. It covers what the usual policies need, among them these workloads for background results:
Pods, Services, Deployments, StatefulSets, DaemonSets, ReplicaSets, Jobs and CronJobs.

A policy about another kind needs a role for it, in the chart that brings the policy. Kyverno picks it up by its label. Apply the role before the policy:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: my-policies:kyverno-reports
  labels:
    rbac.kyverno.io/aggregate-to-reports-controller: "true"
rules:
  - apiGroups: [networking.k8s.io]
    resources: [ingresses]
    verbs: [get, list, watch]
```

| Your policy | Label |
|---|---|
| gives background results (validating, image), or generates objects: the kind that triggers it | `rbac.kyverno.io/aggregate-to-reports-controller` |
| generates objects or changes existing ones: the trigger, and every kind it reads or writes, with the verbs it needs | `rbac.kyverno.io/aggregate-to-background-controller` |
| looks up other objects while a request waits | `rbac.kyverno.io/aggregate-to-admission-controller` |
| deletes objects | `rbac.kyverno.io/aggregate-to-cleanup-controller` |

If a kind is missing, the policy usually isn't Ready and its condition `RBACPermissionsGranted` names the kind. That check looks only at the reports
controller, so also test what a policy generates.

Kyverno checks this when the policy changes and when the admission controller starts, not when a role changes. If the policy was there before the role,
change the policy (an annotation is enough) or restart Kyverno's controllers.

When a role or binding of this chart changes, the pods it concerns restart by themselves. Roles that other charts bring don't do that.

Don't add kinds through `extraResources`: your list would replace the one of this chart.

`kyverno.secretTriggers.enabled` (default `true`) is for policies that a Secret triggers. Set it to `false` if none of your policies does.

## Delete it
**Don't delete the Deployment `kyverno-admission-controller` by hand:** until it's back, nothing protects the cluster.

Delete everything that uses it first. Without Kyverno your policies no longer apply.

**These stay in the cluster:**
- Kyverno's 22 resource definitions, and with them your policies
- its settings (one ConfigMap) and its certificates (Secrets) in the namespace `kyverno`
- sometimes two of its cluster-wide webhooks, `kyverno-cleanup-validating-webhook-cfg` and `kyverno-ttl-validating-webhook-cfg`, because of a fault in
  Kyverno's own clean-up. Remove them after the deletion:

  ```sh
  kubectl delete validatingwebhookconfigurations,mutatingwebhookconfigurations -l webhook.kyverno.io/managed-by=kyverno
  ```

To remove the blueprint itself from your platform, read [Remove a blueprint](https://krateo-platformops.github.io/krateo-docs/next/self-service/blueprints/publish-a-blueprint#remove-a-blueprint) first.

## Update it
An update from 3.9.3 or newer works, and Kyverno goes on protecting the cluster. An installation that began with version
3.9.6 or older keeps its internal names, so deleting it later still leaves its webhooks behind: run the command above after deleting it.

**If your tool renders the chart without looking at the cluster** (`helm template`, Argo CD), it can't see which name is in use. Before updating an
installation that began with 3.9.6 or older, set `kyverno.fullnameOverride` to its name, or the update is refused by Kubernetes. This shows it:

```sh
kubectl -n kyverno get deployment kyverno-admission-controller -o jsonpath='{.metadata.labels.app\.kubernetes\.io/part-of}'
```
