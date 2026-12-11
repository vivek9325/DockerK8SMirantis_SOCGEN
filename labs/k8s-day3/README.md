# Day 3 lab pack: Kubernetes Workloads and Application Networking

Files for the six Day 3 labs. Use them with the Day 3 Lab Guide on the three-node cluster from Day 2
(Kubernetes 1.37, containerd, Calico) and the Docker VM from Days 1 and 2.

| Path | What it is | Used in |
| --- | --- | --- |
| `app/` | tripbook 2: one image, `MODE=web` (port 8080) or `MODE=api` (port 8081, booking counts in Redis), with `/health`, `/ready`, `/version`, `/admin/break` and `/admin/unready` | Built on the Docker VM before Lab 3.1 |
| `k8s/01-pod.yaml` | A single Pod with labels, annotations and resources | Lab 3.1 |
| `k8s/02-pod-multi.yaml` | Init container, native sidecar and app container sharing a volume | Lab 3.1 |
| `k8s/03-static-pod.yaml` | A static Pod for worker1's `/etc/kubernetes/manifests` | Lab 3.1 |
| `k8s/04-web.yaml` | Deployment `web` with ClusterIP, NodePort, headless and LoadBalancer Services | Lab 3.2 |
| `k8s/05-metallb-pool.yaml` | MetalLB address pool and L2 advertisement (edit the addresses) | Lab 3.2 |
| `k8s/06-ingress.yaml`, `06-httproute.yaml` | Host-based Ingress for two apps; optional Gateway API route | Lab 3.3 |
| `k8s/07-rollout.yaml` | Deployment `shop-web` tuned for rolling updates | Lab 3.4 |
| `k8s/08-daemonset.yaml`, `09-jobs.yaml` | A node agent on every node; a Job and a CronJob | Lab 3.4 |
| `k8s/10-shop.yaml` | Three-tier app in namespace `shop`: web, api, Redis, ConfigMap, Ingress | Lab 3.5 |
| `k8s/11-probes.yaml` | Startup, liveness and readiness probes on a slow-starting app | Lab 3.6 |
| `bin/set-id.sh` | Puts your Docker Hub ID into every manifest | Lab 3.1 step 1 |
| `bin/check.sh` | Read-only checker: `bin/check.sh 3.1` ... `3.6` or `all` | End of every lab |
| `bin/cleanup.sh` | Deletes the lab objects; `--all` also removes Traefik and MetalLB | After the course |

## Build the app (Docker VM)

```bash
cd ~/k8s-day3/app
docker build --build-arg VERSION=2.0 -t <your-id>/tripbook:2.0 .
docker build --build-arg VERSION=2.1 --build-arg GREETING="Welcome back to tripbook" -t <your-id>/tripbook:2.1 .
docker push <your-id>/tripbook:2.0 && docker push <your-id>/tripbook:2.1
```

## Versions

Kubernetes 1.37, MetalLB 0.16.2, Traefik Helm chart 43.2.0 (Traefik 3.8.1), Gateway API 1.7.0, Redis 7.4, BusyBox 1.36.
Ingress NGINX is not used: the Kubernetes project retired it in March 2026.

## Notes

- All names and addresses are invented: `tripbook.example.com`, documentation addresses `192.0.2.0/24`.
  The MetalLB pool must be free addresses from YOUR node network.
- Lab-only secrets, never committed. Nothing here needs a password; `.gitignore` excludes `*.env` and kubeconfig files.
- Every manifest was validated against the Kubernetes 1.37 JSON schemas (MetalLB and Gateway API objects against their CRDs).
