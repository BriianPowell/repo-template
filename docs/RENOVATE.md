# Renovate cookbook

`renovate.json` in the repo root is the shared core. Every repo this template came from uses the
same three tiers, in this order (later rules win):

1. **Default:** every update is a pull request that GitHub auto-merges once you approve it.
   This needs the repo's auto-merge setting on, which `scripts/github-setup.sh` enables.
2. **Minor, patch, digest and pin:** pushed straight to `main` after `check` passes on the
   `renovate/**` branch. `prCreation: not-pending` means a pull request only appears if the check
   fails. This needs the Renovate app on the ruleset bypass list (`scripts/github-setup.sh` does
   that) and a CI workflow that also runs on `renovate/**` pushes (`.github/workflows/ci.yml`).
3. **Major:** its own pull request, labelled `major`, waits for your approval.
   `rebaseWhen: conflicted` stops Renovate force-pushing and dismissing that approval.

Add what your language needs below. The snippets are copied from the repos named in each heading.

## Managers

Set `enabledManagers` to exactly what the repo uses, so nothing else is scanned:

| Repo uses | Add to `enabledManagers` | Seen in |
| --- | --- | --- |
| npm | `npm` | fantasy-command-center, powell-place |
| `.nvmrc` | `nvm` | fantasy-command-center, powell-place |
| Python, requirements.txt | `pip_requirements` | campsite-reservation-finder |
| Python, pyproject.toml | `pep621` | fantasy-command-center |
| Go | `gomod` (and `"postUpdateOptions": ["gomodTidyE"]`) | on-air |
| Flux and Kubernetes manifests | `flux`, `kubernetes` | k3s-collective |
| anything with a version in a text file | `custom.regex` | k3s-collective, hass-config |

## Group related updates

One pull request instead of five. Put these before the major rule:

```json
{
  "description": "One pull request for all minor and patch npm dev dependencies.",
  "groupName": "npm dev dependencies (non-major)",
  "matchManagers": ["npm"],
  "matchDepTypes": ["devDependencies"],
  "matchUpdateTypes": ["minor", "patch"]
},
{
  "description": "One pull request for minor and patch Go module updates.",
  "groupName": "go modules (non-major)",
  "matchManagers": ["gomod"],
  "matchUpdateTypes": ["minor", "patch"]
},
{
  "description": "One pull request for minor and patch Python updates.",
  "groupName": "python dependencies (non-major)",
  "matchManagers": ["pep621"],
  "matchUpdateTypes": ["minor", "patch"]
}
```

Keep a dependency that changes behaviour out of the group (campsite-reservation-finder keeps its
search library alone with `"matchPackageNames": ["!camply"]`).

## Always review a package

Some updates should never go straight to `main`, even a patch. Make them a pull request that merges
when you approve:

```json
{
  "description": "Why this one is special, in a sentence.",
  "matchPackageNames": ["next", "@opennextjs/cloudflare", "wrangler"],
  "groupName": "next + opennext + wrangler",
  "automerge": true,
  "automergeType": "pr",
  "platformAutomerge": true,
  "prCreation": "immediate",
  "rebaseWhen": "conflicted"
}
```

The same shape holds a runtime version (`"matchManagers": ["nvm"]`), Home Assistant, AdGuard and
Flux in k3s-collective. For something riskier still, list it on the Dependency Dashboard and update
only when you tick it: `"dependencyDashboardApproval": true`.

## Hold a version back

```json
{
  "description": "Needs vitest 5 as a peer; this repo is on 4.",
  "matchPackageNames": ["@testing-library/jest-dom"],
  "allowedVersions": "<8"
}
```

`"enabled": false` turns a package off entirely (powell-place has one such rule).

## A version Renovate cannot see

A tag in YAML values, an environment variable in a workflow. A regex manager reads it (from
hass-config):

```json
"customManagers": [
  {
    "customType": "regex",
    "description": "hass-oidc-auth version CI installs.",
    "managerFilePatterns": ["/^\\.github\\/workflows\\/ci\\.yaml$/"],
    "matchStrings": ["OIDC_VERSION: (?<currentValue>v\\S+)"],
    "datasourceTemplate": "github-releases",
    "depNameTemplate": "christiaangoossens/hass-oidc-auth"
  }
]
```

If the version has no place for a digest, turn pinning off for it, or the whole pin pull request
fails: `"pinDigests": false`.

## Cooldown

`minimumReleaseAge: "3 days"` waits for a release to age before proposing it. Registries without
usable release dates (ghcr.io, quay.io) need an exemption, or nothing from them is ever proposed:

```json
{
  "matchDatasources": ["docker"],
  "matchPackageNames": ["ghcr.io/**", "quay.io/**"],
  "minimumReleaseAge": null
}
```

## Apps and CI

The Renovate GitHub App must be installed on the repo and be on the `main` ruleset's bypass list
(`scripts/github-setup.sh` adds the bypass; installing the app is a click). The CI workflow must run
on `renovate/**` pushes, because a branch with no pull request triggers nothing else.
