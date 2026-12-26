# Kyverno

Installs [Kyverno](https://kyverno.io/), which checks, changes and creates Kubernetes objects according to your policies. Install it once per cluster,
**in the namespace `kyverno`**: in another one, deleting it leaves its cluster-wide webhooks behind. It brings no policies.

## What must exist first
Nothing.

## Delete it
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
From an older version of this blueprint, an update works only if the Helm release is called `kyverno`. With any other name it is refused with a
clear message, and the installed Kyverno goes on protecting the cluster. To move to the new version then:
1. Delete the old installation.
2. Run the command above: an older version leaves its webhooks behind.
3. Install the new one. Your policies stay, but no policy applies in between.
