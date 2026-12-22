#!/usr/bin/env bash
# Shows the image and ready replicas each environment is running, refreshed every two seconds.
while true; do
  clear
  printf "%-10s %-38s %s\n" ENV IMAGE READY
  for env in dev staging prod; do
    img=$(kubectl -n "podinfo-$env" get deploy podinfo -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
    rdy=$(kubectl -n "podinfo-$env" get deploy podinfo -o jsonpath='{.status.readyReplicas}/{.spec.replicas}' 2>/dev/null)
    printf "%-10s %-38s %s\n" "$env" "${img:--}" "${rdy:--}"
  done
  echo
  kubectl -n argocd get applications -o custom-columns='APP:.metadata.name,SYNC:.status.sync.status,HEALTH:.status.health.status,REVISION:.status.sync.revision' 2>/dev/null | cut -c1-80
  sleep 2
done
