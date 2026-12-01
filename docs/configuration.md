---
type: Configuration
title: kyverno configuration
description: The value surface of the kyverno blueprint: a closed root with global and the upstream passthrough key, and why helm forces that key open.
resource: kyverno
tags:
  - krateo
  - configuration
  - values
  - policy
timestamp: 2026-11-17T00:00:00+00:00
---
# Configuration

```
root additionalProperties: false
  global     type object, open    injected by the installer, propagated to the subchart
  kyverno  type object, open    passthrough to the upstream chart
```

## Why `kyverno` is open rather than typed

Because helm forces it, not as a preference.

helm validates a chart's `values.schema.json` against **coalesced** values, not against what a
caller supplied: `chartutil.ToRenderValues` runs `CoalesceValues` first and
`ValidateAgainstSchema` on the result, and `coalesceDeps` always creates a key named after each
dependency and merges that dependency's own defaults into it. So this chart's values **always**
carry the upstream chart's full default set under `kyverno`, whatever this repository's
`values.yaml` says. A closed or typed node there would refuse the chart's own defaults at every
install and upgrade.

The consequence, stated plainly: the generated CRD also accepts anything under
`spec.kyverno`. That is a cost of helm's coalescing rather than a choice. Typing upstream's
entire values surface is the only way to close it, and would mean maintaining a mirror that
drifts on every upstream release for keys nobody sets.

## Why the root is closed, and why `global` is declared

The root accepts nothing but the two keys above. `global` is declared because the installer
injects it, so a closed root must validate it; the installer's component contract requires this,
and a publish cannot catch its absence because `helm lint` validates `values.yaml`, which has
no `global`.

## What the installer can set today

Nothing. `componentValues.kyverno` is not declared in the installer's own
`values.schema.json`, and `componentValues` is `additionalProperties: false`, so no value can
reach this chart from an Installer CR. Changing that is a deliberate two-part change: declare the
key in the installer **first**, since the CRD must offer it before any CR can carry it.
