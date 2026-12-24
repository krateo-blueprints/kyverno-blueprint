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
