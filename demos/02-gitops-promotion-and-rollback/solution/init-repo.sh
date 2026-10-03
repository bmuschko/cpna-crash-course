#!/usr/bin/env bash
# Seeds an empty remote Git repository with the demo's desired state.
set -euo pipefail
if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <git-remote-url>   (an empty public repository, for example on GitHub)" >&2
  exit 1
fi
here="$(cd "$(dirname "$0")" && pwd)"
dir="${GITOPS_DIR:-$HOME/cnpa-gitops}"
if [[ -e "$dir" ]]; then
  echo "$dir already exists. Remove it or set GITOPS_DIR to another path." >&2
  exit 1
fi
mkdir -p "$dir"
cp -R "$here/podinfo" "$dir/"
cd "$dir"
git init -q -b main
git add .
git commit -q -m "Add podinfo base and dev, staging, prod overlays"
git remote add origin "$1"
git push -q -u origin main
echo "Pushed to $1 from $dir"
echo "Next: export GITOPS_REPO=$1 and run setup/up.sh"
