# Day 4 lab pack: Kubernetes Storage, Security and Operations

Files for the nine Day 4 labs. Use them with the Day 4 Lab Guide on the three-node cluster from Day 2
(cp1, worker1, worker2; Kubernetes 1.37, containerd, Calico) with MetalLB and Traefik from Day 3.

| Path | What it is | Used in |
| --- | --- | --- |
| `k8s/00-namespace.yaml` | Namespace `day4` | Setup |
| `k8s/10-emptydir.yaml`, `11-hostpath.yaml` | emptyDir (disk and memory) and hostPath volumes | Lab 4.1 |
| `k8s/12-local-pv.yaml` | Static provisioning: StorageClass, local PV on worker1, PVC, Pod | Lab 4.1 |
| `k8s/13-dynamic-pvc.yaml` | Dynamic provisioning with `local-path`: PVC and Redis with persistence | Lab 4.1 |
| `k8s/20-configmap.yaml`, `21-secret-pod.yaml` | ConfigMap as env and files; Secret as env and files; immutable ConfigMap | Lab 4.2 |
| `k8s/30-` to `35-*.yaml` | nodeSelector, affinity and anti-affinity, taints and tolerations, LimitRange and ResourceQuota, an unschedulable Pod, a second scheduler | Lab 4.3 |
| `k8s/40-rbac.yaml`, `41-user-rbac.yaml` | ServiceAccount, Role, ClusterRole, bindings, an in-Pod API client; bindings for user `maya` and group `dev-team` | Lab 4.4 |
| `k8s/50-shop.yaml` to `53-*.yaml` | The Day 3 shop, default-deny and allow NetworkPolicies, test Pods | Lab 4.5 |
| `k8s/60-` to `62-*.yaml` | php-apache sample app, HorizontalPodAutoscaler (autoscaling/v2), load generator | Lab 4.6 |
| `charts/tripbook/` | A small Helm chart with a pre-install/pre-upgrade hook and a test | Lab 4.7 |
| `ops/get-etcd-tools.sh`, `etcd-backup.sh`, `etcd-restore.sh` | etcd tools matching the cluster, snapshot backup, guided restore | Lab 4.8 |
| `ops/k8s-repo.sh` | Points apt at another Kubernetes minor version for upgrades | Lab 4.8 |
| `ops/audit-policy.yaml`, `ops/enable-audit.sh`, `ops/audit-view.sh` | API audit policy, a script that turns audit logging on, and a short viewer for the log | Lab 4.9 |
| `trouble/` | Seven broken workloads for the troubleshooting lab | Lab 4.9 |
| `bin/set-id.sh` | Puts your Docker Hub ID into the manifests and the chart | Setup |
| `bin/netcheck.sh` | Tests the shop's network paths: allowed or BLOCKED | Lab 4.5 |
| `bin/make-user.sh` | Creates a certificate user and kubeconfig through the CSR API | Lab 4.4 |
| `bin/break.sh` | Starts the troubleshooting scenarios: `list`, `1`..`7`, `all`, `node`, `reset` | Lab 4.9 |
| `bin/check.sh` | Read-only checker: `bin/check.sh 4.1` ... `4.9` or `all` | End of every lab |
| `bin/cleanup.sh` | Deletes the lab objects; `--all` also removes metrics-server and local-path | After the course |

## Versions

Kubernetes 1.37 (upgrade lab: to 1.38), etcd 3.7.0 (the version kubeadm 1.37 deploys), Helm 4,
local-path-provisioner 0.0.38, metrics-server 0.9.1, Redis 7.4, BusyBox 1.36,
`registry.k8s.io/hpa-example` (from the Kubernetes HPA walkthrough), tripbook 2.0 and 2.1 (built on Day 3).

## Safety notes

- Lab-only secrets, never committed. Type secret values with `read -rs`; never put them in files, chat or screenshots.
  `.gitignore` excludes keys, certificates, kubeconfigs, `.env` files and etcd snapshots.
- An etcd snapshot contains every Secret in the cluster. `ops/etcd-backup.sh` writes it with mode 600 in a 700 folder.
- `ops/etcd-restore.sh` replaces the whole cluster state. It asks you to type RESTORE first. Lab clusters only.
- `--kubelet-insecure-tls` (metrics-server) is a lab shortcut. Production clusters use signed kubelet serving certificates.
- All names and addresses are invented: `example.com`, documentation addresses `192.0.2.0/24`.

Author: Vivek Arora, StackMaster Tech (vivek9325@gmail.com, linkedin.com/in/vivek11arora).
