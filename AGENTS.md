# repo-template

<!-- TODO: two sentences on what this repo is. -->

## Verify before you finish

Run these and fix failures before reporting a task done. Report which ones you ran.

- `pre-commit run --all-files`: merge markers, private keys, large files, whitespace, secrets, and
  local-only files. CI (`.github/workflows/ci.yml`, job `check`) runs the same hooks.

<!-- TODO: add the exact lint, test and build commands, taken from CI or package scripts.
     Write 'none found' rather than guessing. -->

## Commands

- `scripts/github-setup.sh [-n] [owner/repo]`: applies the merge settings, secret scanning and the
  `main` ruleset with `gh`. `-n` prints and changes nothing. Install the Renovate app on the repo
  first: the ruleset lists it as a bypass actor and GitHub answers 422 until it is installed.

## Layout

- `.github/rulesets/main.json`: the `main` branch ruleset the script applies. The required check
  name must match the CI job name (`check`).
- `.github/workflows/release.yml` and `.github/release.yml`: a pushed tag `vX.Y.Z` on a commit that
  is on `main` creates a GitHub release with generated notes, grouped by pull request label.
  Language repos add build and packaging steps and attach files.
- `docs/RENOVATE.md`: how to extend `renovate.json` for a language. Delete it from a real repo.

## Conventions

- Renovate policy: minor, patch, digest and pin updates go straight to `main` after `check` passes;
  majors are a pull request. Keep the CI job named `check` and running on `renovate/**` pushes.
- Pin GitHub Actions by commit SHA with the tag in a trailing comment.
- Never read, print or commit secrets (`.env`, keys, tokens).
- When a change alters a command, the layout or a convention above, update this file in the same
  change.
- Do not commit or push unless asked.
