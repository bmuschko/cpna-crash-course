#!/usr/bin/env bash
# Returns the cluster and the GitOps repo to their pre-session state without reinstalling tooling.
set -uo pipefail
cd "$(dirname "$0")"
source ./versions.env
kubectl config use-context kind-cnpa >/dev/null
pkill -f "03-platform-api-with-crd/solution/controller.sh" 2>/dev/null
kubectl delete validatingpolicies.policies.kyverno.io require-pinned-images --ignore-not-found
kubectl delete workspaces.platform.example.com --all --ignore-not-found 2>/dev/null
kubectl delete crd workspaces.platform.example.com --ignore-not-found
kubectl delete namespace demo-reconcile demo-signals team-a team-b --ignore-not-found --wait=false
if [[ -d "${GITOPS_DIR:-$HOME/cnpa-gitops}/.git" ]]; then
  ../02-gitops-promotion-and-rollback/solution/promote.sh staging "$PODINFO_OLD" "Reset staging for the next session"
  ../02-gitops-promotion-and-rollback/solution/promote.sh prod "$PODINFO_OLD" "Reset prod for the next session"
fi
echo "Reset complete."
