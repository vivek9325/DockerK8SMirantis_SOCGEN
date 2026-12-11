#!/usr/bin/env bash
# Undo kubeadm init/join on this node so the lab can be repeated. Run with sudo on each node.
set -u
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
kubeadm reset --force
rm -rf /etc/cni/net.d /var/lib/calico
iptables -F && iptables -t nat -F && iptables -t mangle -F && iptables -X
[ -n "${SUDO_USER:-}" ] && rm -f "/home/$SUDO_USER/.kube/config"
echo "Node reset. containerd, kubelet, kubeadm and kubectl stay installed."
