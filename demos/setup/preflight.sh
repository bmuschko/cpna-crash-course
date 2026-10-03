#!/usr/bin/env bash
# Checks the cluster ten minutes before a session and warms the demo 4 app.
set -uo pipefail
cd "$(dirname "$0")"
ok=0
check() { if eval "$2" >/dev/null 2>&1; then echo "PASS  $1"; else echo "FAIL  $1"; ok=1; fi; }
kubectl config use-context kind-cnpa >/dev/null 2>&1
check "kube context is kind-cnpa" "[[ \$(kubectl config current-context) == kind-cnpa ]]"
check "three nodes Ready" "[[ \$(kubectl get nodes --no-headers | grep -c ' Ready') == 3 ]]"
check "metrics API answers" "kubectl top nodes"
check "Kyverno admission controller ready" "kubectl -n kyverno rollout status deploy/kyverno-admission-controller --timeout=5s"
for env in dev staging prod; do
  check "podinfo-$env Synced and Healthy" \
    "[[ \$(kubectl -n argocd get application podinfo-$env -o jsonpath='{.status.sync.status}/{.status.health.status}') == Synced/Healthy ]]"
done
check "no leftover policy from a previous run" "! kubectl get validatingpolicies.policies.kyverno.io require-pinned-images"
check "no leftover Workspace CRD" "! kubectl get crd workspaces.platform.example.com"
check "demo-reconcile namespace absent" "! kubectl get ns demo-reconcile"
check "GitOps clone present at \${GITOPS_DIR:-\$HOME/cnpa-gitops}" "[[ -d \${GITOPS_DIR:-\$HOME/cnpa-gitops}/.git ]]"
if kubectl get ns demo-signals -o jsonpath='{.status.phase}' 2>/dev/null | grep -q Terminating; then
  echo "WAIT  demo-signals is still terminating; rerun in a minute"; ok=1
else
  kubectl apply -f ../04-observability-signals/solution/podinfo.yaml >/dev/null && echo "PASS  demo 4 app applied so metrics are warm by section 6"
fi
exit $ok
