---
type: Architecture
title: kyverno-blueprint architecture
description: How the wrapper chart, its single upstream dependency and core-provider's crdgen combine into one installer component, and the two constraints that shaped it.
resource: kyverno
tags:
  - krateo
  - architecture
  - policy
  - admission-control
timestamp: 2026-11-17T00:00:00+00:00
---
# Architecture

## Three layers

```
Installer CR  spec.features / spec.components
    |
    v
CompositionDefinition kyverno        <- core-provider generates a CRD from values.schema.json
    |
    v
composition instance (Kyverno)
    |
    v
helm release kyverno        <- this wrapper chart
    |
    v
upstream kyverno 3.9.2          <- the single dependency, unmodified
```

## The two constraints that shaped this chart

**The schema serves two readers with different inputs.** helm validates `values.schema.json`
against *coalesced* values, which always include the upstream subchart's full defaults.
core-provider's crdgen turns the same file into the CRD that validates what a user sets in a
composition spec. One file, two audiences — which is why the root is closed while the subchart
key must be open. See [configuration.md](configuration.md).

**The served apiVersion derives from the chart version.** `composition.krateo.io/v3-9-3` comes from
`3.9.3`. On a component with live composition instances, changing that number turns an installer
pin change into a GVK migration — which is why the cloudnative-pg and external-secrets blueprints
mirror upstream exactly. kyverno has no CompositionDefinition on any cluster, so this one could
take a patch bump when it needed a fix. See [api.md](api.md).

## What this chart does not do

It doesn't patch upstream's code. Its own objects are ClusterRoles: two with the workload kinds that Kyverno's reports and background controllers read
(`helm/kyverno/templates/read-role.yaml`), and two for policies that a Secret triggers (`helm/kyverno/templates/secret-triggers.yaml`, on by default). Everything else is values; `helm/kyverno/values.yaml` explains each one.
