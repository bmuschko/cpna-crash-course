#!/usr/bin/env bash
# Deletes the demo cluster and everything in it.
set -euo pipefail
kind delete cluster --name cnpa
