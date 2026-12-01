---
type: Runbook
title: Releasing the kyverno blueprint
description: The tag rule (the tag is the published chart version) and what release-oci.yaml does and refuses.
resource: kyverno
tags:
  - krateo
  - release
  - runbook
  - oci
  - policy
timestamp: 2026-11-17T00:00:00+00:00
---
# Release

## The tag rule

**The tag is the chart version.** Push a plain `X.Y.Z` tag (no `v`, no pre-release) and that exact
version is published. `helm/kyverno/Chart.yaml` carries the `CHART_VERSION` placeholder, which
`release-oci.yaml` stamps from the tag; nothing is rewritten and nothing is suffixed.

The chart version is independent of the upstream kyverno chart it wraps (that is the pinned
dependency in `Chart.yaml`). The chart has no CompositionDefinition, so its version moves no served
apiVersion.

## What a release does

`release-oci.yaml` calls the organisation's shared `release-oci` workflow:

1. `lint.yaml` must already have **succeeded** on the commit; a commit no lint run ever passed on is
   refused.
2. Before anything is pushed: the version is checked to be a plain `X.Y.Z`, the `PACKAGES_TOKEN`
   secret must be present (value never printed), the chart's images are gated, and the index's own
   content checks run on the package.
3. The chart is pushed to `oci://ghcr.io/krateo-blueprints/charts/kyverno:<tag>` and then to the
   Marketplace index, **operators** channel, from the bytes GHCR holds. A published version is
   immutable: an identical re-release is skipped, a different one is refused.
4. A final job asserts the package is exactly `kyverno-<tag>.tgz`.

A manual run (`workflow_dispatch`) is a dry run by default and needs `chart_version`.

## Bumping the upstream version

Change the dependency version in `Chart.yaml`, then tag the next free number.
