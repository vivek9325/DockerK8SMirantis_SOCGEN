#!/usr/bin/env bash
# Remove what the Day 4 labs created. Keeps metrics-server and local-path unless you pass --all.
# Leaves namespace shop (Day 3) in place but removes its NetworkPolicies.
set -u
cd "$(dirname "$0")/.." || exit 1
helm uninstall tripbook -n helm-demo 2>/dev/null
kubectl delete namespace day4 quota-demo outside trouble trouble-quota helm-demo --ignore-not-found
kubectl delete -f k8s/51-netpol-deny.yaml -f k8s/52-netpol-allow.yaml --ignore-not-found
kubectl delete -f k8s/35-second-scheduler.yaml --ignore-not-found 2>/dev/null
kubectl delete pv pv-worker1-data --ignore-not-found
kubectl delete storageclass local-manual --ignore-not-found
kubectl delete clusterrolebinding reporter-views-nodes --ignore-not-found
kubectl delete clusterrole node-viewer --ignore-not-found
kubectl delete csr maya --ignore-not-found
kubectl label node worker1 disk- 2>/dev/null
kubectl taint node worker2 dedicated=batch:NoSchedule- 2>/dev/null
echo "On worker1 you may also remove the data: sudo rm -rf /srv/tripbook-data /tmp/day4-hostpath"
echo "On cp1: rm -rf ~/day4-users (lab user keys); backups stay in /var/backups/etcd until you delete them"
if [ "${1:-}" = --all ]; then
  kubectl delete -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.38/deploy/local-path-storage.yaml --ignore-not-found
  kubectl delete -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.9.1/components.yaml --ignore-not-found
fi
