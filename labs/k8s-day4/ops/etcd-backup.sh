#!/usr/bin/env bash
# Save an etcd snapshot on a kubeadm control-plane node and print its status.
#   sudo ops/etcd-backup.sh [backup-dir]       (default /var/backups/etcd)
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
command -v etcdctl >/dev/null && command -v etcdutl >/dev/null || { echo "run ops/get-etcd-tools.sh first"; exit 1; }
dir="${1:-/var/backups/etcd}"
pki=/etc/kubernetes/pki/etcd
install -d -m 0700 "$dir"
file="$dir/etcd-$(hostname)-$(date +%Y%m%d-%H%M%S).db"
# The snapshot holds every object in the cluster, Secrets included: keep it private.
umask 077
etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert="$pki/ca.crt" --cert="$pki/server.crt" --key="$pki/server.key" \
  snapshot save "$file"
etcdutl --write-out=table snapshot status "$file"
ls -l "$file"
