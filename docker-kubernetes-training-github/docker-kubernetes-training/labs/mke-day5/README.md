# Day 5 lab pack: Mirantis Kubernetes Engine 4

Files for the six Day 5 labs. Use them with the Day 5 Lab Guide on three fresh Ubuntu 24.04 VMs
(mke1 manager, mke2 and mke3 workers) plus an admin workstation that runs `mkectl`.

| Path | What it is | Used in |
| --- | --- | --- |
| `prep/hosts.txt` | Lab names and addresses (CPLB virtual IP, three nodes) | Setup |
| `prep/node-prep.sh` | Checks and prepares an MKE 4 node: OS, x86_64, cgroups v2, CPU and RAM, inotify limits, swap, firewalld | Setup |
| `prep/workstation-prep.sh` | Installs mkectl (pinned to 4.2.2), kubectl 1.35, yq and an SSH key on the workstation | Setup |
| `mke/configure-mke4.sh` | Writes the lab hosts, external address and control plane load balancer into the mke4.yaml from `mkectl init` | Lab 5.1 |
| `mke/mke4-lab-settings.yaml` | Reference: the settings that script writes | Lab 5.1 |
| `k8s/10-tripbook.yaml` | tripbook web 2.0 and web-canary 2.1, api, Redis | Lab 5.4 |
| `k8s/20-gateway.yaml`, `21-routes.yaml` | EnvoyProxy (NodePort), Gateway on `mke-gateway-ingress`, HTTPRoutes (path, header, weighted canary, HTTPS) | Lab 5.4 |
| `k8s/30-teams.yaml` | Namespaces team-dev and team-qa, and a custom permission (Role) | Lab 5.3 |
| `support/tripbook-support-bundle.yaml` | troubleshoot.sh SupportBundle spec: tripbook objects, logs and analyzers | Lab 5.5 |
| `trouble/` | Four broken scenarios | Lab 5.6 |
| `bin/set-id.sh` | Puts your Docker Hub ID into the manifests | Setup |
| `bin/mkcert-lab.sh` | Self-signed certificate into a TLS Secret; the key never stays on disk | Labs 5.4, 5.6 |
| `bin/gw-ports.sh`, `bin/canary-count.sh` | Find a Gateway's node ports; count which version answers | Lab 5.4 |
| `bin/dump-scan.sh` | First look at a support dump: layout, biggest files, trouble words | Labs 5.5, 5.6 |
| `bin/break.sh` | Starts the troubleshooting scenarios: `list`, `1`..`4`, `all`, `node`, `reset` | Lab 5.6 |
| `bin/check.sh` | Read-only checker: `bin/check.sh 5.1` ... `5.6` or `all` | End of every lab |
| `bin/cleanup.sh` | Deletes the lab namespaces (the MKE cluster stays) | After the course |

## Versions

MKE 4.2.2 (mkectl v4.2.2; Kubernetes 1.35 on k0s), Gateway API v1 resources on the Envoy Gateway controller
that MKE manages, tripbook 2.0 and 2.1 (built on Day 3), Redis 7.4, BusyBox 1.36.

## Safety notes

- Lab-only secrets, never committed. The MKE admin password and user passwords are typed, never stored in files.
  The MKE licence is applied in the Dashboard, so it never sits in `mke4.yaml`.
- `.gitignore` excludes `mke4.yaml`, kubeconfigs, keys, certificates, licences, support dumps and bundles.
- Support dumps contain cluster configuration and logs. Keep them private and delete them when the case is closed.
- All names and addresses are invented: `example.com`, documentation addresses `192.0.2.0/24`.

Author: Vivek Arora, StackMaster Tech (vivek9325@gmail.com, linkedin.com/in/vivek11arora).
