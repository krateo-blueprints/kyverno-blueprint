---
type: Example
title: Basic kyverno example
description: The composition exactly as the installer emits it: an empty spec, because no value can reach this chart from an Installer CR today.
resource: kyverno
tags:
  - krateo
  - example
  - policy
timestamp: 2026-11-17T00:00:00+00:00
---
# Basic example

[composition.yaml](composition.yaml) is the composition as the installer emits it.

```yaml
apiVersion: composition.krateo.io/v3-9-3
kind: Kyverno
metadata:
  name: kyverno
  namespace: krateo-system
spec: {}
```

## Why the spec is empty

Not for brevity. `componentValues.kyverno` is not declared in the installer's schema, so an
empty spec is the **only** shape an installer-managed instance can have. See
[usage.md](../../docs/usage.md).

The upstream chart therefore runs on its own defaults, with the single exception of the `helm.sh/resource-policy: keep` annotation this wrapper adds to the CRDs.
