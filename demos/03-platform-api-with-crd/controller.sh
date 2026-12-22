#!/usr/bin/env bash
# A deliberately tiny controller: observe every Workspace, compare, act, repeat.
set -uo pipefail
echo "workspace-controller started, reconciling every 3 seconds"
while true; do
  for ws in $(kubectl get workspaces -o jsonpath='{.items[*].metadata.name}'); do
    read -r uid team cpu mem < <(kubectl get workspace "$ws" \
      -o jsonpath='{.metadata.uid} {.spec.team} {.spec.cpu} {.spec.memory}')
    # Declares everything a workspace needs; apply is idempotent, so unchanged objects are left alone.
    kubectl apply -f - <<YAML 2>&1 | grep -v unchanged | sed "s/^/[$ws] /"
apiVersion: v1
kind: Namespace
metadata:
  name: $ws
  labels:
    platform.example.com/team: $team
  ownerReferences:
    - apiVersion: platform.example.com/v1alpha1
      kind: Workspace
      name: $ws
      uid: $uid
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: compute
  namespace: $ws
spec:
  hard:
    requests.cpu: "$cpu"
    requests.memory: $mem
    limits.memory: $mem
---
apiVersion: v1
kind: LimitRange
metadata:
  name: defaults
  namespace: $ws
spec:
  limits:
    - type: Container
      defaultRequest:
        cpu: 50m
        memory: 64Mi
      default:
        memory: 256Mi
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: team-edit
  namespace: $ws
subjects:
  - kind: Group
    name: $team
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: edit
  apiGroup: rbac.authorization.k8s.io
YAML
    phase=$(kubectl get workspace "$ws" -o jsonpath='{.status.phase}')
    if [[ "$phase" != "Ready" ]]; then
      kubectl patch workspace "$ws" --subresource=status --type=merge \
        -p "{\"status\":{\"phase\":\"Ready\",\"namespace\":\"$ws\"}}" >/dev/null && echo "[$ws] status set to Ready"
    fi
  done
  sleep 3
done
