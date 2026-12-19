#!/usr/bin/env bash
# Installs terraform and kind into ~/bin (Cloud Shell keeps $HOME between sessions).
set -euo pipefail
mkdir -p "$HOME/bin"
if [ ! -x "$HOME/bin/terraform" ]; then
  cd /tmp
  curl -fsSLo terraform.zip https://releases.hashicorp.com/terraform/1.9.8/terraform_1.9.8_linux_amd64.zip
  python3 -c "import zipfile,os; zipfile.ZipFile('/tmp/terraform.zip').extractall(os.path.expanduser('~/bin'))"
  chmod +x "$HOME/bin/terraform"
  rm -f terraform.zip
fi
if [ ! -x "$HOME/bin/kind" ]; then
  curl -fsSLo "$HOME/bin/kind" https://kind.sigs.k8s.io/dl/v0.24.0/kind-linux-amd64
  chmod +x "$HOME/bin/kind"
fi
grep -q 'HOME/bin' "$HOME/.bashrc" || echo 'export PATH=$HOME/bin:$PATH' >> "$HOME/.bashrc"
export PATH="$HOME/bin:$PATH"
terraform -version | head -1
kind --version
