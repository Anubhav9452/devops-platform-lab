#!/usr/bin/env bash
# Builds the cluster, installs ArgoCD and registers the demo app.
set -euo pipefail
export PATH="$HOME/bin:$PATH"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cd "$ROOT/terraform"
# After a Cloud Shell reset the kind containers are gone but the state file remains.
if ! kubectl get nodes >/dev/null 2>&1; then
  echo ">> Cluster not reachable, resetting stale state"
  rm -f terraform.tfstate terraform.tfstate.backup
  kind delete cluster --name devops-lab 2>/dev/null || true
fi

terraform init -input=false
terraform apply -auto-approve

kubectl apply -f "$ROOT/argocd/application.yaml"
kubectl -n argocd wait --for=jsonpath='{.status.health.status}'=Healthy \
  application/demo-app --timeout=300s || true

echo
kubectl get applications -n argocd
kubectl get pods -n demo
echo
echo "Next: ./scripts/ui.sh   (ArgoCD UI password and port-forward)"
