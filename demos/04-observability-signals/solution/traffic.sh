#!/usr/bin/env bash
# Sends a mix of successful and failing requests through a port-forward.
set -uo pipefail
kubectl -n demo-signals port-forward svc/podinfo 9898:9898 9797:9797 >/dev/null 2>&1 &
pf=$!
trap 'kill $pf 2>/dev/null' EXIT
sleep 2
for i in $(seq 1 40); do curl -s -o /dev/null localhost:9898/; done
for i in $(seq 1 10); do curl -s -o /dev/null localhost:9898/status/500; done
echo "Sent 40 requests returning 200 and 10 returning 500."
echo
echo "Request counters from the app's /metrics endpoint:"
curl -s localhost:9797/metrics | grep -E '^http_requests_total' | head -6
