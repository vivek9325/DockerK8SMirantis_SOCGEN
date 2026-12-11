#!/usr/bin/env bash
# Install etcdctl and etcdutl on a control-plane node, matching the etcd version kubeadm runs.
#   sudo ops/get-etcd-tools.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
ver=$(grep -oP 'image: \S+/etcd:\K[0-9]+\.[0-9]+\.[0-9]+' /etc/kubernetes/manifests/etcd.yaml)
arch=$(dpkg --print-architecture)                      # amd64 or arm64
pkg="etcd-v${ver}-linux-${arch}.tar.gz"
url="https://github.com/etcd-io/etcd/releases/download/v${ver}"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
echo "etcd in this cluster: ${ver}; downloading ${pkg}"
curl -fsSL -o "$tmp/$pkg" "$url/$pkg"
curl -fsSL -o "$tmp/SHA256SUMS" "$url/SHA256SUMS"
(cd "$tmp" && grep " ${pkg}\$" SHA256SUMS | sha256sum -c -)
tar -xzf "$tmp/$pkg" -C "$tmp"
install -m 0755 "$tmp/etcd-v${ver}-linux-${arch}/etcdctl" "$tmp/etcd-v${ver}-linux-${arch}/etcdutl" /usr/local/bin/
etcdctl version
etcdutl version
