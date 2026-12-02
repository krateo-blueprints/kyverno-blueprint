---
type: Usage
title: Using the kyverno blueprint
description: How this component is installed by the Krateo installer, what can be configured today, and what changing that would require.
resource: kyverno
tags:
  - krateo
  - usage
  - installer
  - policy
timestamp: 2026-11-17T00:00:00+00:00
---
# Usage

## It is not installed directly

This chart is pinned as a component of the Krateo installer and rendered as a composition by
core-provider. There is no standalone `helm install` path.

```yaml
# the installer's component pin
- name: kyverno
  version: "3.9.3"
  repo: oci://ghcr.io/krateo-blueprints/charts
```

It is brought in by `features.identityLifecycle`, which is why a failure to register this component also withholds `identity-lifecycle`: that component declares `requiresApiGroups: [policies.kyverno.io]`, served only once this one installs.

## What can be configured today

**Nothing.** `componentValues.kyverno` is not declared in the installer's own
`values.schema.json`, and that object is `additionalProperties: false`, so no value can reach
this chart from an Installer CR. An undeclared key is pruned silently — the write succeeds and
the value vanishes — so this is a hard limit rather than a discouraged path.

## Making it configurable

Two changes, in this order:

1. **Declare `componentValues.kyverno` in the installer**, and release that first. The CRD
   must offer the key before any CR can carry it.
2. Then set it. The wrapper passes it through to the upstream chart unchanged.

Doing them in the other order writes a value the CRD does not declare, which is pruned without
error.

**Listing compositions.** Use the fully-qualified resource: `kubectl get kyvernoes.composition.krateo.io -A`. The short form `kubectl get kyverno` is ambiguous: the upstream Kyverno CRDs (group `kyverno.io`) declare the category `kyverno`, which kubectl resolves before a resource name, so it lists those CRDs and not this blueprint's compositions.
