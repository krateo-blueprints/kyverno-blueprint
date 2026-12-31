# kyverno-blueprint

## What is this

Krateo blueprint wrapping the upstream [`kyverno`](https://github.com/kyverno/kyverno) Helm chart, pinned as an installer
component and published to `oci://ghcr.io/krateo-blueprints/charts/kyverno` on the **operators**
channel.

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

## Install

Not installed directly. It is pinned as a component of the Krateo installer and rendered as a
composition by core-provider, which generates a `Kyverno` CRD from this chart's
`values.schema.json` and serves it at `composition.krateo.io/v3-9-3`.

```yaml
# the installer's component pin
- name: kyverno
  version: "3.9.3"
  repo: oci://ghcr.io/krateo-blueprints/charts
```

**Listing compositions.** Use the fully-qualified resource: `kubectl get kyvernoes.composition.krateo.io -A`. The short form `kubectl get kyverno` is ambiguous: the upstream Kyverno CRDs (group `kyverno.io`) declare the category `kyverno`, which kubectl resolves before a resource name, so it lists those CRDs and not this blueprint's compositions.

## Configure

Two keys, and both are open objects:

| key | what it is |
|---|---|
| `global` | injected by the installer at install time, and propagated by helm to the upstream subchart |
| `kyverno` | passthrough to the upstream chart |

The root is **closed** — no other key is accepted. See [docs/configuration.md](docs/configuration.md)
for why `kyverno` must be open rather than typed.

## What this chart changes about upstream

No upstream code is patched. The main changes, all explained in [values.yaml](helm/kyverno/values.yaml):

- the CRDs stay when the chart is removed (`helm.sh/resource-policy: keep`)
- Kyverno's controllers have a read role of their own instead of the standard role `view`. To add kinds, see
  [What Kyverno may read](helm/kyverno/README.md#what-kyverno-may-read)
- the rights that Krateo's own policies need

## Examples

[examples/basic](examples/basic) — the composition as the installer emits it. See
[docs/examples.md](docs/examples.md).

## Docs

- [docs/configuration.md](docs/configuration.md) — the values surface and why it is shaped this way
- [docs/api.md](docs/api.md) — the generated kind, group and served version
- [docs/examples.md](docs/examples.md) — the examples and what they demonstrate
- [docs/release.md](docs/release.md) — how to release, and the tag rule
- [docs/log.md](docs/log.md) — what changed and why, with measurements

## Develop & release

`lint.yaml` must pass on a commit before `release-oci.yaml` will publish it: the release
refuses a commit no lint run ever succeeded on. Then tag a plain `X.Y.Z`; that tag is the
published chart version, stamped into `Chart.yaml`'s `CHART_VERSION` placeholder. See [docs/release.md](docs/release.md).
