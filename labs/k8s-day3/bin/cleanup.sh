#!/usr/bin/env bash
# Remove what the Day 3 labs created. Keeps MetalLB and Traefik unless you pass --all.
set -u
cd "$(dirname "$0")/.." || exit 1
kubectl delete -f k8s/11-probes.yaml -f k8s/10-shop.yaml -f k8s/09-jobs.yaml -f k8s/08-daemonset.yaml \
  -f k8s/07-rollout.yaml -f k8s/06-ingress.yaml -f k8s/04-web.yaml -f k8s/02-pod-multi.yaml -f k8s/01-pod.yaml \
  --ignore-not-found
kubectl delete -f k8s/06-httproute.yaml --ignore-not-found 2>/dev/null
echo "Remove the static Pod yourself: sudo rm /etc/kubernetes/manifests/static-clock.yaml (on worker1)"
if [ "${1:-}" = --all ]; then
  helm uninstall traefik -n traefik 2>/dev/null; kubectl delete namespace traefik --ignore-not-found
  kubectl delete -f k8s/05-metallb-pool.yaml --ignore-not-found
  kubectl delete -f https://raw.githubusercontent.com/metallb/metallb/v0.16.2/config/manifests/metallb-native.yaml --ignore-not-found
fi
