#!/usr/bin/env bash
# Point apt at another Kubernetes minor version on pkgs.k8s.io (one repository per minor version).
#   sudo ops/k8s-repo.sh 1.38      then: apt-get update && apt-cache madison kubeadm
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
minor="${1:?usage: sudo ops/k8s-repo.sh <major.minor>, for example 1.38}"
[[ "$minor" =~ ^1\.[0-9]+$ ]] || { echo "expected something like 1.38"; exit 1; }
f=/etc/apt/sources.list.d/kubernetes.list
sed -i -E "s#/core:/stable:/v1\.[0-9]+/deb/#/core:/stable:/v${minor}/deb/#" "$f"
cat "$f"
apt-get update -qq
apt-cache madison kubeadm | head -5
