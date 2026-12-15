#!/usr/bin/env bash
# Applies the GitHub settings every repo shares. They live on GitHub, not in the files, so a
# repo created from this template does not have them until this runs.
#
#   scripts/github-setup.sh [-n] [owner/repo]
#
# -n          print what would run and change nothing
# owner/repo  defaults to the repo of the current directory
#
# Needs the gh CLI, logged in as someone with admin on the repo. It is safe to run again: the
# settings are set to fixed values and the ruleset is updated in place.
#
# The values are the ones set by hand on repo-template, except auto-merge and web sign-off, which
# are on here. Two things are NOT done here and need a click:
#   - install the Renovate GitHub App on the repo BEFORE running this: the ruleset lists it as a
#     bypass actor, and GitHub answers 422 ("integration must be part of the ruleset source")
#     until the app is installed on the repo
#   - first run of Pages or any environment, if you add one
set -euo pipefail

dry=0
if [ "${1:-}" = "-n" ]; then
  dry=1
  shift
fi

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="${1:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}"

run() {
  if [ "$dry" = 1 ]; then
    printf '+ %s\n' "$*"
  else
    "$@"
  fi
}

echo "Repo: $repo"

# Merging: squash or rebase only, auto-merge on (PRs merge once approved and `check` passes), and
# the head branch deleted afterwards. No wiki or projects; issues stay on.
run gh repo edit "$repo" \
  --enable-squash-merge \
  --enable-rebase-merge \
  --enable-merge-commit=false \
  --enable-auto-merge \
  --delete-branch-on-merge \
  --enable-wiki=false \
  --enable-projects=false

# Squash commits get the PR title and body; "Update branch" is offered on PRs; web edits need a
# sign-off. Secret scanning and push protection on (free for public repos).
payload='{
  "squash_merge_commit_title": "PR_TITLE",
  "squash_merge_commit_message": "PR_BODY",
  "allow_update_branch": true,
  "web_commit_signoff_required": true,
  "security_and_analysis": {
    "secret_scanning": { "status": "enabled" },
    "secret_scanning_push_protection": { "status": "enabled" }
  }
}'
if [ "$dry" = 1 ]; then
  printf '+ gh api -X PATCH repos/%s --input - <<< %s\n' "$repo" "$(printf '%s' "$payload" | tr -d '\n ')"
else
  printf '%s' "$payload" | gh api -X PATCH "repos/$repo" --input - >/dev/null
fi

# The `main` ruleset: PRs with a code-owner review, a passing `check`, no force pushes or deletion.
# The repo admin role and the Renovate app bypass it, which is how Renovate pushes minor and patch
# updates straight to main after `check` passes on its branch.
ruleset="$here/.github/rulesets/main.json"
id="$(gh api "repos/$repo/rulesets" --jq '.[] | select(.name == "main") | .id' 2>/dev/null || true)"
if [ -n "$id" ]; then
  echo "Updating ruleset main (id $id)"
  run gh api -X PUT "repos/$repo/rulesets/$id" --input "$ruleset" --silent
else
  echo "Creating ruleset main"
  run gh api -X POST "repos/$repo/rulesets" --input "$ruleset" --silent
fi

echo "Done."
