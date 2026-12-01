---
type: API
title: kyverno API
description: The Kyverno CRD generated from this chart's values.schema.json, and why the served apiVersion forces the chart to mirror upstream's version.
resource: kyverno
tags:
  - krateo
  - api
  - crd
  - schema
  - policy
timestamp: 2026-11-17T00:00:00+00:00
---
# API

core-provider generates a CRD from this chart's `values.schema.json`:

| | |
|---|---|
| kind | `Kyverno` |
| group | `composition.krateo.io` |
| served version | `composition.krateo.io/v3-9-3` |
| scope | namespaced |

## The served version is derived from the chart version

`composition.krateo.io/v3-9-3` comes from chart version `3.9.3`. **That is why a chart version is never changed casually:** changing the chart version moves the served
apiVersion, and moving the served apiVersion on a component with live composition instances is a
GVK migration, not a version bump.

## spec

`spec.global` and `spec.kyverno` are objects, and nothing inside them is validated by
admission — see [configuration.md](configuration.md) for why. A bad value is therefore caught at
helm render time, surfacing as `ChartRenderable=False` on the composition rather than as a
rejected write.
