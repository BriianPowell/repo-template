# repo-template

Starting point for new repos, drawn from the repos Renovate already runs in (on-air,
grafana-dashboards, hass-config, k3s-collective, fantasy-command-center, campsite-reservation-finder,
powell-place). It holds what they share and nothing language-specific.

## Start a repo from it

```sh
gh repo create BriianPowell/<name> --template BriianPowell/repo-template --public --clone
cd <name>
# first: install the Renovate app on the new repo (the ruleset names it as a bypass actor, and
# GitHub rejects the ruleset with a 422 until the app is installed there)
./scripts/github-setup.sh            # merge settings, secret scanning, the `main` ruleset
repo_init                            # .envrc for direnv; AGENTS.md and CLAUDE.md exist already
pre-commit install
```

Then, by hand:

- Enable branch rules only after the first push to `main` (the ruleset blocks direct pushes).
- Replace this README, fill in `AGENTS.md`, and delete `docs/RENOVATE.md` once you have taken what
  you need from it.

(`repo_init` leaves existing files alone, so it only adds the `.envrc`.)

## What is in it

| Path | What it does |
| --- | --- |
| `renovate.json` | The shared Renovate policy: PR by default, minor and patch pushed to `main` after `check`, majors reviewed. Per-language additions are in `docs/RENOVATE.md`. |
| `.github/workflows/ci.yml` | One job named `check` that runs pre-commit, on pull requests and on `renovate/**` pushes. Actions pinned by SHA. Add your language's steps to it. |
| `.github/workflows/release.yml`, `.github/release.yml` | Push a tag `vX.Y.Z` (on a commit that is on `main`) and a GitHub release appears with notes grouped by label. A hyphenated tag is a pre-release. Add build and packaging steps for your language. |
| `.github/rulesets/main.json` | The `main` branch ruleset: PRs, one approval, code-owner review, `check` must pass, no force push or deletion. The Renovate app and repo admin bypass it. |
| `scripts/github-setup.sh` | Applies the ruleset and the merge, auto-merge, web sign-off and secret-scanning settings with `gh`. `-n` is a dry run. |
| `.pre-commit-config.yaml` | Merge markers, private keys, large files, whitespace, `ripsecrets`, and a hook that refuses `.envrc`. |
| `.github/CODEOWNERS`, `PULL_REQUEST_TEMPLATE.md` | Owner of everything, and the PR description template. |
| `AGENTS.md`, `CLAUDE.md` | Agent notes skeleton (the same one `repo_init` writes); `CLAUDE.md` imports it. |
| `.editorconfig`, `.gitignore`, `LICENSE` | Two-space indent, LF; local-only files ignored; Apache-2.0. |

## Where the repos differ

Not in the template, because they are not shared:

- **Language tooling:** npm, Go, Python and Flux each add their own Renovate manager, CI steps and
  `.nvmrc` / `.go-version`.
- **Required check name:** most repos call it `check`; grafana-dashboards uses `pre-commit` and
  k3s-collective `flate test`. If you rename the job, change `required_status_checks` in
  `.github/rulesets/main.json` too.
- **Squash message and branch deletion** differ slightly between the older repos; the script applies
  the common values.
- **Reviews:** the ruleset requires one approval. On a repo where you are the only committer, set
  `required_approving_review_count` to `0` in `.github/rulesets/main.json`.
- **AI notes:** `.memories/` (gitignored, k3s-collective) holds private incident notes that do not
  belong in a public repo; add it to `.gitignore` if you keep one.
