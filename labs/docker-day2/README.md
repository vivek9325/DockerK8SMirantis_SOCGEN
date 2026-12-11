# Docker Day 2 lab pack: Docker Completion and Kubernetes Foundations

Files for the six Day 2 labs. Use them with the Day 2 Lab Guide.

- **Labs 2.1 to 2.3 (Docker):** on the Day 1 Docker VM, which already has Docker Engine 29 and the image `tripbook:1.1`.
- **Labs 2.4 to 2.6 (Kubernetes):** on three new Ubuntu 24.04 VMs, `cp1`, `worker1` and `worker2`
  (2 vCPU, 4 GB, 20 GB disk each), with internet access to `download.docker.com`, `pkgs.k8s.io`,
  `registry.k8s.io`, Docker Hub, `quay.io` and `raw.githubusercontent.com`. Copy the pack to all three.

| Path | What it is | Used in |
| --- | --- | --- |
| `docker/journeys.json` | The app's data with one extra journey (1005, Chennai to Lisbon) | Lab 2.1 |
| `docker/daemon.json` | Day 1 daemon settings plus an `insecure-registries` entry for the lab registry | Lab 2.3 |
| `k8s/node-prep.sh` | Prepares a node: swap off, IP forwarding, containerd with the systemd cgroup driver, kubelet/kubeadm/kubectl 1.37 held | Lab 2.4, on every node |
| `k8s/kubeadm-config.yaml` | `kubeadm init` configuration: API address, Pod and Service ranges, kube-proxy mode | Lab 2.5 |
| `k8s/validate.sh` | Checks nodes, system Pods, `/readyz`, Calico, then deploys a test app across workers and tests Service and DNS | Lab 2.6 |
| `k8s/reset-node.sh` | Undoes `kubeadm init`/`join` on a node so the labs can be repeated | Appendix |
| `bin/check.sh` | Read-only checker: `bin/check.sh 2.1` ... `2.6`, or `docker` for 2.1 to 2.3 | End of every lab |
| `bin/cleanup.sh` | Removes the Docker lab containers and networks; `--all` also deletes their volumes | After the course |

## Quick start

```bash
# Docker VM
bin/check.sh docker

# Every Kubernetes node
sudo k8s/node-prep.sh && bin/check.sh 2.4

# cp1, after kubeadm init, Calico and the joins
k8s/validate.sh
```

## Notes

- Versions: Kubernetes 1.37 (set `K8S_MINOR=1.38` for `node-prep.sh` once 1.38 is out and tested), containerd 2 from
  Docker's apt repository, Calico 3.33.1.
- All names and addresses are invented: `registry.example.com`, documentation addresses `192.0.2.0/24`.
- Lab-only secrets, never committed. A Docker Hub token is typed at a `read -rs` prompt and passed with
  `--password-stdin`; a kubeadm join token lives only in your terminal. `.gitignore` excludes `*.env`,
  `*.tgz` and kubeconfig files.
