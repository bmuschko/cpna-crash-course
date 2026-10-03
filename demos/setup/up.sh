#!/usr/bin/env bash
# Creates the kind cluster and installs everything the six demos need.
set -euo pipefail
cd "$(dirname "$0")"
source ./versions.env

need() { command -v "$1" >/dev/null 2>&1 || { echo "Missing '$1'. Install it and rerun." >&2; exit 1; }; }
need docker; need kind; need kubectl; need git; need python3

found="$(kind version | awk '{print $2}')"
[[ "$found" == "$KIND_VERSION" ]] || echo "Note: tested with kind $KIND_VERSION, found $found."

if ! kind get clusters 2>/dev/null | grep -qx cnpa; then
  kind create cluster --name cnpa --image "$K8S_NODE_IMAGE" --config kind-cluster.yaml --wait 120s
fi
kubectl config use-context kind-cnpa >/dev/null

echo "==> metrics-server $METRICS_SERVER_VERSION"
kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/download/${METRICS_SERVER_VERSION}/components.yaml" >/dev/null
if ! kubectl -n kube-system get deploy metrics-server -o jsonpath='{.spec.template.spec.containers[0].args}' | grep -q kubelet-insecure-tls; then
  kubectl -n kube-system patch deployment metrics-server --type=json \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
fi

echo "==> Argo CD $ARGOCD_VERSION"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl apply -n argocd --server-side --force-conflicts \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml" >/dev/null
# Polls Git every 30 seconds instead of 3 minutes so pushes show up during the demo.
kubectl -n argocd patch configmap argocd-cm --type=merge -p '{"data":{"timeout.reconciliation":"30s"}}' >/dev/null
kubectl -n argocd rollout restart statefulset argocd-application-controller >/dev/null

echo "==> Kyverno $KYVERNO_VERSION"
kubectl apply --server-side --force-conflicts \
  -f "https://github.com/kyverno/kyverno/releases/download/${KYVERNO_VERSION}/install.yaml" >/dev/null

echo "==> Warming podinfo images on every node"
kubectl apply -f image-warmer.yaml >/dev/null

echo "==> Waiting for rollouts"
kubectl -n kube-system rollout status deploy/metrics-server --timeout=300s
kubectl -n argocd rollout status deploy/argocd-server --timeout=300s
kubectl -n argocd rollout status deploy/argocd-repo-server --timeout=300s
kubectl -n argocd rollout status statefulset/argocd-application-controller --timeout=300s
kubectl -n kyverno rollout status deploy/kyverno-admission-controller --timeout=300s
kubectl -n kyverno rollout status deploy/kyverno-reports-controller --timeout=300s
kubectl -n kube-system rollout status ds/image-warmer --timeout=600s
kubectl -n kube-system delete ds image-warmer >/dev/null

if [[ -n "${GITOPS_REPO:-}" ]]; then
  echo "==> Argo CD Applications for $GITOPS_REPO"
  sed "s#GITOPS_REPO#${GITOPS_REPO}#g" ../02-gitops-promotion-and-rollback/solution/applications.yaml | kubectl apply -f - >/dev/null
else
  echo "GITOPS_REPO is not set, so the Argo CD Applications were skipped."
  echo "Export GITOPS_REPO=https://github.com/<you>/<repo>.git and rerun before demo 2."
fi

echo
echo "Ready. Argo CD UI: kubectl -n argocd port-forward svc/argocd-server 8080:443"
echo "Admin password:    kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo"
