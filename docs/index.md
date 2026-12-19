---
type: Component
title: kyverno-blueprint
description: Krateo blueprint wrapping the upstream kyverno Helm chart, pinned as an installer component and published on the operators channel.
resource: kyverno
tags:
  - krateo
  - blueprint
  - policy
  - admission-control
timestamp: 2026-11-17T00:00:00+00:00
---
# kyverno-blueprint

Wraps the upstream [`kyverno`](https://github.com/kyverno/kyverno) Helm chart as a Krateo blueprint.

| | |
|---|---|
| published | `oci://ghcr.io/krateo-blueprints/charts/kyverno` |
| channel | operators |
| chart version | `3.9.3`, a literal; the dependency is upstream `3.10.0` |
| generated kind | `Kyverno`, served at `composition.krateo.io/v3-9-3` |

It exists to fix a defect: upstream ships no root `values.schema.json`, without which core-provider's crdgen cannot build a composition CRD and the CompositionDefinition never registers. It also adds `helm.sh/resource-policy: keep` to the CRDs so that disabling the feature cannot delete them or the ClusterPolicies they hold.

## Where to go next

- [overview.md](overview.md) — how the wrapper, the subchart and crdgen fit together
- [usage.md](usage.md) — how it is installed and configured
- [configuration.md](configuration.md) — the value surface and why it is shaped this way
- [api.md](api.md) — the generated CRD contract
- [release.md](release.md) — the tag rule
- [log.md](log.md) — what changed and why
