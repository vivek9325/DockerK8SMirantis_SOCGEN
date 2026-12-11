#!/usr/bin/env bash
# Prepare the admin workstation that runs mkectl (Ubuntu 24.04; the Docker VM from Day 1 works).
#   prep/workstation-prep.sh            (as your normal user; it uses sudo where needed)
set -euo pipefail
MKECTL_VERSION="${MKECTL_VERSION:-v4.2.2}"   # must match the MKE 4 release you install
KUBE_MINOR="${KUBE_MINOR:-1.35}"              # MKE 4.2 runs Kubernetes 1.35
here="$(cd "$(dirname "$0")" && pwd)"

echo "== mkectl $MKECTL_VERSION (official install script)"
curl -fsSL -o /tmp/mke-install.sh https://raw.githubusercontent.com/MirantisContainers/mke-release/refs/heads/main/install.sh
echo "   Downloaded /tmp/mke-install.sh: read it before it runs, or press Ctrl+C now."; sleep 5
sudo MKECTL_VERSION="$MKECTL_VERSION" /bin/bash /tmp/mke-install.sh
mkectl version

echo "== kubectl $KUBE_MINOR"
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/v${KUBE_MINOR}/deb/Release.key" | sudo gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v${KUBE_MINOR}/deb/ /" | sudo tee /etc/apt/sources.list.d/kubernetes.list >/dev/null
sudo apt-get update -qq && sudo apt-get install -y -qq kubectl jq unzip openssl >/dev/null
kubectl version --client | head -1

echo "== yq (edits mke4.yaml)"
if ! command -v yq >/dev/null; then
  sudo curl -fsSL -o /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64
  sudo chmod 0755 /usr/local/bin/yq
fi
yq --version

echo "== SSH key for mkectl"
[ -f "$HOME/.ssh/id_ed25519" ] || ssh-keygen -t ed25519 -N '' -f "$HOME/.ssh/id_ed25519" -C "mke-lab"
echo "   Copy it to each node (you type each node's password once):"
echo "   for n in mke1 mke2 mke3; do ssh-copy-id -i ~/.ssh/id_ed25519.pub <user>@\$n; done"

echo "== Lab names"
while read -r ip name _; do
  [[ -z "$ip" || "$ip" = \#* ]] && continue
  grep -qE "^${ip}[[:space:]]+${name}\b" /etc/hosts || echo "$ip $name" | sudo tee -a /etc/hosts >/dev/null
done < "$here/hosts.txt"
grep -E 'mke' /etc/hosts
