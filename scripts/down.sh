#!/usr/bin/env bash
# Destroys the cluster. Run this before closing Cloud Shell.
set -euo pipefail
export PATH="$HOME/bin:$PATH"
cd "$(dirname "$0")/../terraform"
terraform destroy -auto-approve
