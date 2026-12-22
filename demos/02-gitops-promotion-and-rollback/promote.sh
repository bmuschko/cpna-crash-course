#!/usr/bin/env bash
# Promotes a podinfo version to one environment by committing to Git, never by touching the cluster.
set -euo pipefail
if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <dev|staging|prod> <version> [commit message]" >&2
  exit 1
fi
env="$1"; version="$2"
msg="${3:-Promote podinfo $version to $env}"
dir="${GITOPS_DIR:-$HOME/cnpa-gitops}"
file="$dir/podinfo/overlays/$env/kustomization.yaml"
[[ -f "$file" ]] || { echo "No overlay at $file" >&2; exit 1; }
cd "$dir"
git pull -q --rebase
sed -i.bak "s/newTag: .*/newTag: $version/" "$file" && rm -f "$file.bak"
if git diff --quiet; then
  echo "$env already declares $version, nothing to commit."
  exit 0
fi
git diff --stat
git commit -q -am "$msg"
git push -q
git log --oneline -1
# Asks Argo CD to re-read Git now instead of waiting for its polling interval.
kubectl -n argocd annotate application "podinfo-$env" argocd.argoproj.io/refresh=normal --overwrite >/dev/null
