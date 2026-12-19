#!/usr/bin/env bash
# Prints the ArgoCD admin password and starts the UI port-forward.
set -euo pipefail
echo "ArgoCD login -> user: admin"
echo -n "password: "
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
echo
echo "Open Cloud Shell Web Preview on port 8080 (Ctrl+C to stop)"
kubectl port-forward svc/argocd-server -n argocd 8080:80
