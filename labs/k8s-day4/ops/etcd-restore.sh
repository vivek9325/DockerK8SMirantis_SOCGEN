#!/usr/bin/env bash
# Restore a single-member, kubeadm-managed (stacked) etcd from a snapshot. DESTRUCTIVE:
# every change made after the snapshot is lost. Lab use on cp1 only.
#   sudo ops/etcd-restore.sh /var/backups/etcd/<file>.db
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
snap="${1:?usage: sudo ops/etcd-restore.sh <snapshot.db>}"
[ -f "$snap" ] || { echo "no such file: $snap"; exit 1; }
man=/etc/kubernetes/manifests
park=/etc/kubernetes/manifests-parked
# Read this member's settings from the kubeadm etcd manifest.
name=$(grep -oP -- '--name=\K\S+' "$man/etcd.yaml")
peer=$(grep -oP -- '--initial-advertise-peer-urls=\K\S+' "$man/etcd.yaml")
data=$(grep -oP -- '--data-dir=\K\S+' "$man/etcd.yaml")
etcdutl --write-out=table snapshot status "$snap"
echo "Member ${name}, peer URL ${peer}, data dir ${data}"
read -rp "Type RESTORE to replace the cluster state with this snapshot: " answer
[ "$answer" = RESTORE ] || { echo "cancelled"; exit 1; }

echo "[1/5] Stopping the control plane (moving static Pod manifests to ${park})"
mkdir -p "$park"
mv "$man"/*.yaml "$park"/
for _ in $(seq 1 60); do
  crictl ps --name 'etcd|kube-apiserver' -q | grep -q . || break
  sleep 2
done

echo "[2/5] Restoring the snapshot into ${data}.restored"
rm -rf "${data}.restored"
etcdutl snapshot restore "$snap" \
  --name "$name" \
  --initial-cluster "${name}=${peer}" \
  --initial-advertise-peer-urls "$peer" \
  --data-dir "${data}.restored"

old="${data}.before-restore-$(date +%Y%m%d-%H%M%S)"
echo "[3/5] Swapping data directories (old data kept in ${old})"
mv "$data" "$old"
mv "${data}.restored" "$data"

echo "[4/5] Starting the control plane again"
mv "$park"/*.yaml "$man"/
rmdir "$park"
systemctl restart kubelet

echo "[5/5] Waiting for the API server (up to 5 minutes)"
for _ in $(seq 1 60); do
  kubectl --kubeconfig=/etc/kubernetes/admin.conf get --raw /readyz >/dev/null 2>&1 && break
  sleep 5
done
kubectl --kubeconfig=/etc/kubernetes/admin.conf get nodes
echo "Done. When you are happy, delete ${old}"
