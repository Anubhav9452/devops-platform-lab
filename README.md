# devops-platform-lab

A small end-to-end DevOps platform: infrastructure as code, a secured CI pipeline,
and GitOps delivery to Kubernetes. Everything is rebuilt from Git with one command.

## Architecture

```mermaid
flowchart LR
  Dev[Developer] -->|git push| GH[GitHub repo]
  GH --> CI[GitHub Actions: build, Trivy scan, push]
  CI --> GHCR[(GHCR image registry)]
  GH -->|k8s manifests| Argo[ArgoCD]
  Argo -->|auto-sync| K8s[kind cluster]
  GHCR -->|image pull| K8s
  TF[Terraform] -->|provisions| K8s
  TF -->|installs via Helm| Argo
```

## Stack

| Layer | Tool | Location |
|---|---|---|
| Infrastructure as code | Terraform (kind and helm providers) | `terraform/` |
| Cluster | kind (Kubernetes in Docker) | created by Terraform |
| CI | GitHub Actions, Trivy image scan | `.github/workflows/ci.yml` |
| Registry | GitHub Container Registry (GHCR) | pushed by CI |
| GitOps CD | ArgoCD (automated sync, prune, self-heal) | `argocd/`, `k8s/` |
| App | Flask API with health endpoint, non-root Dockerfile | `app/` |
| Helper scripts | Bash | `scripts/` |

## Quick start (Google Cloud Shell)

Cloud Shell is free and already has Docker, kubectl and Helm. Open https://shell.cloud.google.com, then:

```bash
# first time only (or if your home folder was wiped)
git clone git@github.com:Anubhav9452/devops-platform-lab.git ~/devops-platform-lab
cd ~/devops-platform-lab
./scripts/install-tools.sh
source ~/.bashrc

# build everything (5-10 min the first time)
./scripts/up.sh

# open the ArgoCD UI (then use Web Preview on port 8080)
./scripts/ui.sh

# before closing Cloud Shell
./scripts/down.sh
```

Requirements: an SSH key added to GitHub (`ssh-keygen -t ed25519` and add the public key
under GitHub Settings > SSH and GPG keys), a public repo and a public GHCR package.
In Settings > Actions > General, set workflow permissions to "Read and write".

## What the scripts do

| Script | Purpose |
|---|---|
| `scripts/install-tools.sh` | Installs terraform and kind into `~/bin` |
| `scripts/up.sh` | Terraform apply (cluster and ArgoCD), registers the app, waits for Healthy |
| `scripts/ui.sh` | Prints the ArgoCD admin password and starts the port-forward |
| `scripts/down.sh` | Terraform destroy |

## GitOps demo

1. Change `replicas: 2` to `replicas: 3` in `k8s/deployment.yaml`.
2. Commit and push.
3. Watch the ArgoCD UI. A third pod appears within about 3 minutes with no `kubectl apply`.

## CI pipeline

On every push: build the image, scan with Trivy (fails on fixable CRITICAL CVEs),
and on `main` push `:<sha>` and `:latest` to GHCR.

## Cost

About zero. Cloud Shell is free, GitHub Actions is free for public repos, and the cluster
runs inside Cloud Shell. The same Terraform pattern can target GKE by swapping the provider.

## Troubleshooting (real issues hit while building this)

| Symptom | Cause and fix |
|---|---|
| `kubectl` or `terraform apply` fails after reopening Cloud Shell | The VM was recycled and the kind containers are gone, but the state file remains. `./scripts/up.sh` resets the stale state automatically. |
| `Unable to resolve action aquasecurity/trivy-action@0.28.0` | Old unprefixed tags were removed after the March 2026 trivy-action supply-chain incident. Use a v-prefixed tag such as `@v0.36.0`. |
| GHCR push `denied` | Set workflow permissions to Read and write, and give the repo Write access under the package settings. |
| ArgoCD `ImagePullBackOff` | The GHCR package is private. Make it public or add an image pull secret. |
| Docker Desktop froze the laptop | Moved the lab to Cloud Shell. Locally, cap WSL2 memory in `.wslconfig`. |

## Roadmap

- Pin GitHub Actions to commit SHAs
- Prometheus and Grafana via Terraform Helm releases
- Kyverno policies and Cosign image signing
- CI step that updates the image tag in `k8s/` instead of using `latest`
- GKE module with Workload Identity
