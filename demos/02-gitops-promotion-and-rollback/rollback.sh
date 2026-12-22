#!/usr/bin/env bash
# Rolls back the most recent promotion by reverting its commit, so Git stays the source of truth.
set -euo pipefail
dir="${GITOPS_DIR:-$HOME/cnpa-gitops}"
cd "$dir"
git pull -q --rebase
if [[ "$(git log -1 --format=%s)" != "Promote podinfo "* ]]; then
  echo "The latest commit is not a promotion, nothing to roll back: $(git log --oneline -1)" >&2
  exit 1
fi
git log --oneline -1
git revert --no-edit HEAD >/dev/null
git push -q
git log --oneline -1
for env in dev staging prod; do
  kubectl -n argocd annotate application "podinfo-$env" argocd.argoproj.io/refresh=normal --overwrite >/dev/null
done
