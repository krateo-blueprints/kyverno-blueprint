---
type: Log
title: kyverno changelog
description: Notable changes to the kyverno blueprint, with the measurements that settled each decision.
resource: kyverno
tags:
  - krateo
  - changelog
  - log
  - policy
timestamp: 2026-11-17T00:00:00+00:00
---
# Log

## Unreleased

Upstream dependency 3.9.2 -> 3.10.0 (Kyverno v1.19.2 -> v1.20.0). **Kyverno 1.20 no longer executes the legacy
`kyverno.io` policy types** (ClusterPolicy, Policy, CleanupPolicy, ClusterCleanupPolicy, PolicyException): their
CRDs stay served, but nothing evaluates them, and an install or upgrade is refused while any exist unless
`kyverno.upgrade.acknowledgeLegacyPoliciesNotEnforced=true` is set. No served CRD version changes; the
`policies.kyverno.io` types are unaffected. This wrapper sets no new value: the acknowledgement is the
operator's decision, not a default. The `helm.sh/resource-policy: keep` blocks still reach all 22 CRDs
(measured by rendering both versions).

## 3.9.3

Released 2026-11-17, the same day as 3.9.2, because 3.9.2 delivered only half of what it claimed.

**3.9.2 annotated 11 of the 22 CRDs, not 22.** Its `values.yaml` set `crds.annotations`, which
reaches upstream's `crds` subchart — kyverno.io, reports.kyverno.io and wgpolicyk8s.io. The other
11, every `policies.kyverno.io` CRD, come from a **separate `kyverno-api` subchart** whose values
declare their own top-level `annotations: {}` that `crds.annotations` cannot reach.

Found by keycloak-provider-kog, who pulled the published artifact before testing it rather than
trusting its description, and measured 11 of 22 with a `helm template`. Confirmed here against
upstream's source: `kyverno/api`, `charts/kyverno-api/values.yaml` line 2.

**The unprotected half was the half that mattered most.** identity-lifecycle's own decision guard
is a NamespacedMutatingPolicy and a NamespacedValidatingPolicy on `policies.kyverno.io/v1`, so a
feature-off would have deleted the CRDs holding its forged-stamp refusal. demo's
`tenant-namespace-on-login` was protected, being a `kyverno.io` ClusterPolicy — which is why the
gap could have gone unnoticed by checking only the obvious object.

Fix: a second values block, `kyverno-api.annotations`. Still values-only, no patched upstream
code and no duplicated template. Measured: 22 CRDs, 22 with `keep`.

**Why a patch bump and not a re-cut of 3.9.2.** 3.9.2 is published, to GHCR and to the
Marketplace index, and had already been pulled. A released tag is never re-cut. The version no
longer mirrors upstream's 3.9.2, which is a documented exception: kyverno has no
CompositionDefinition on krateo-057 or krateo-demo, so moving the served apiVersion from
`v3-9-2` to `v3-9-3` migrates nothing.

## 3.9.2 — initial

Created 2026-11-17.

**It fixes a defect.** Upstream ships no root `values.schema.json` at any version, and
core-providers crdgen builds a composition CRD from that file. Without one the
CompositionDefinition never registers. Measured on 2026-11-17, the kyverno CD sat at
`Synced=False: create failed: error getting JSON schema: open kyverno/values.schema.json: file
does not exist`, which also withheld `identity-lifecycle`, whose
`requiresApiGroups: [policies.kyverno.io]` was then never served.

**It protects the CRDs.** kyvernos CRDs are rendered by its own `crds` subchart rather than
placed in a chart `crds/` directory, so helm deletes them on uninstall and takes every
`ClusterPolicy` stored in them. This chart sets upstreams own documented `crds.annotations`
knob to add `helm.sh/resource-policy: keep`.

### Decisions, and what settled them

**The chart mirrors upstream's version.** A composition's served apiVersion derives from the
chart version, so a krateo-specific version line would have moved `Kyverno` from
upstream's number to `0.1.0` and made every installer pin change a GVK migration. Mirroring
keeps the pin change `repo:`-only. Measured on demo on 2026-11-17: `cloudnative-pg` served
`composition.krateo.io/v0-29-1` with one live instance, and `external-secrets` served
`v2-14-0` with one, so the migration would have been real rather than theoretical.

**The root is closed; the subchart key is open.** The first draft declared only `global` and
closed the root around it. That would have failed **every** install: `coalesceDeps` always
creates a key per dependency and merges its defaults in, and helm validates this schema against
the coalesced result. Corrected before publishing, from helm v3.21.3's source
(`chartutil.ToRenderValues` -> `CoalesceValues` -> `ValidateAgainstSchema`).

**Workflows are byte-identical copies** from `krateo-blueprints/ingress-blueprint`, the existing
repository for upstream wrapper charts on this channel, so they stay diffable against their
source rather than drifting independently.
