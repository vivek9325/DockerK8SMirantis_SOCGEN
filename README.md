<p align="center">
  <img src="assets/banner.svg" alt="Docker and Kubernetes: 5-day hands-on training by StackMaster Tech. From your first container to an enterprise cluster." width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Duration-5%20Days-0E1830?style=for-the-badge" alt="Duration: 5 days">
  <img src="https://img.shields.io/badge/Labs-32-FF8A3D?style=for-the-badge" alt="32 labs">
  <img src="https://img.shields.io/badge/Level-Beginner%20%E2%86%92%20Advanced-2DD4BF?style=for-the-badge" alt="Level: beginner to advanced">
  <img src="https://img.shields.io/badge/Format-100%25%20Hands--on-F25F5C?style=for-the-badge" alt="100% hands-on">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Docker-29-2496ED?style=flat-square&logo=docker&logoColor=white" alt="Docker 29">
  <img src="https://img.shields.io/badge/Kubernetes-1.37-326CE5?style=flat-square&logo=kubernetes&logoColor=white" alt="Kubernetes 1.37">
  <img src="https://img.shields.io/badge/containerd-2-575757?style=flat-square" alt="containerd 2">
  <img src="https://img.shields.io/badge/Calico-3.33-F5B83D?style=flat-square" alt="Calico 3.33">
  <img src="https://img.shields.io/badge/MetalLB-0.16-0E1830?style=flat-square" alt="MetalLB 0.16">
  <img src="https://img.shields.io/badge/Traefik-3.8-24A1C1?style=flat-square&logo=traefikproxy&logoColor=white" alt="Traefik 3.8">
  <img src="https://img.shields.io/badge/Helm-4-0F1689?style=flat-square&logo=helm&logoColor=white" alt="Helm 4">
  <img src="https://img.shields.io/badge/Gateway%20API-v1-60A5FA?style=flat-square" alt="Gateway API v1">
  <img src="https://img.shields.io/badge/MKE-4.2-FF8A3D?style=flat-square" alt="MKE 4.2">
  <img src="https://img.shields.io/badge/Ubuntu-24.04-E95420?style=flat-square&logo=ubuntu&logoColor=white" alt="Ubuntu 24.04">
</p>

<h3 align="center">🐳 Run it. ☸️ Orchestrate it. 🔐 Secure it. 🏢 Run it at enterprise scale.</h3>

<p align="center">
  A lab-first course that starts with installing Docker on a bare Ubuntu VM and ends with an enterprise Kubernetes platform.<br>
  On the way you build two clusters yourself: one with <b>kubeadm</b> and one with <b>Mirantis Kubernetes Engine 4</b>.
</p>

<p align="center">
  <a href="#why">Why</a> •
  <a href="#path">Learning path</a> •
  <a href="#day1">Day 1</a> •
  <a href="#day2">Day 2</a> •
  <a href="#day3">Day 3</a> •
  <a href="#day4">Day 4</a> •
  <a href="#day5">Day 5</a> •
  <a href="#setup">Lab setup</a> •
  <a href="#quickstart">Quick start</a> •
  <a href="#safety">Safety</a> •
  <a href="#author">Author</a>
</p>

<p align="center">
  <img src="assets/stats.svg" alt="5 days, 32 labs, 10 guides, 5 lab packs, 2 clusters built from scratch" width="100%">
</p>

---

<a id="why"></a>
## ✨ Why this course

<table>
  <tr>
    <td width="33%" valign="top">
      <h4>🧪 Lab-first, not slide-first</h4>
      Every topic ends at a keyboard. All 32 labs have numbered steps, results to compare with, and solutions and clean-up in the appendix.
    </td>
    <td width="33%" valign="top">
      <h4>🏗️ Build it before you use it</h4>
      You install Docker Engine yourself and build a kubeadm cluster from three bare Ubuntu machines. On Day 5 you install MKE 4 with <code>mkectl</code>.
    </td>
    <td width="33%" valign="top">
      <h4>🧳 One app, five days</h4>
      <b>tripbook</b> grows with you: a container on Day 1, a three-tier app on Day 3, a Helm chart on Day 4, and a canary behind Gateway API on Day 5.
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <h4>✅ A checker for every lab</h4>
      Each lab pack has a read-only <code>bin/check.sh</code>. It prints PASS or FAIL with a hint, so you know you're done before you move on.
    </td>
    <td width="33%" valign="top">
      <h4>🩺 Break it, then fix it</h4>
      Two troubleshooting labs give you symptoms only: eleven broken workloads and two broken nodes to diagnose from evidence.
    </td>
    <td width="33%" valign="top">
      <h4>📅 Current, not legacy</h4>
      Docker Engine 29, Kubernetes 1.37 with containerd 2, native sidecars, Gateway API, Helm 4 and MKE 4.2. There's no dockershim, and Ingress NGINX (retired in March 2026) isn't used.
    </td>
  </tr>
</table>

### 👥 Who it's for

| 💻 Developers | ⚙️ DevOps & platform engineers | 🛡️ Ops, SRE & support teams |
| :---: | :---: | :---: |
| Package apps as images and ship them to Kubernetes | Build, secure and upgrade clusters | Run, monitor and troubleshoot what's in production |

**Prerequisites:** Linux command line (files, permissions, `sudo`, `apt`, `systemctl`), editing files with `nano` or `vi`, SSH, and basic networking (IP addresses, ports, DNS, HTTP). No previous Docker or Kubernetes experience is needed.

### 🏆 What you'll be able to do

- ✅ Install and configure **Docker Engine**, and explain what namespaces and cgroups do for a container
- ✅ Run, limit, inspect and debug containers; **build lean images** with a good Dockerfile and a health check
- ✅ Keep data in **volumes**, connect containers on **user-defined networks**, and publish images to **Docker Hub** and a **private registry**
- ✅ Build a **Kubernetes cluster with kubeadm** (containerd, Calico) and validate it end to end
- ✅ Run apps with **Pods, Deployments, Services, Ingress**, rollouts and rollbacks, **Jobs**, **CronJobs** and **health probes**
- ✅ Add **persistent storage**, **ConfigMaps and Secrets**, scheduling rules and resource limits
- ✅ Lock clusters down with **RBAC** and **NetworkPolicies**, and scale apps with **HPA**
- ✅ Package apps with **Helm**, **back up and restore etcd**, drain nodes and **upgrade** a cluster
- ✅ Deploy **Mirantis Kubernetes Engine 4**, manage **grants and SSO**, route with **Gateway API** and work with **support dumps**
- ✅ **Troubleshoot** workloads and nodes from what Kubernetes tells you

---

<a id="path"></a>
## 🗺️ The learning path

<p align="center">
  <img src="assets/journey.svg" alt="Learning path: Day 1 Docker fundamentals, Day 2 Docker completion and Kubernetes foundations, Day 3 workloads and application networking, Day 4 storage, security and operations, Day 5 Mirantis Kubernetes Engine 4." width="100%">
</p>

| | Day | Topic | Labs | ⏱️ Lab time | 📦 Lab pack |
| :---: | :---: | --- | :---: | :---: | --- |
| 🐳 | **1** | Docker Fundamentals & Container Management | 1.1 – 1.5 | 3 h 15 | [`labs/docker-day1`](labs/docker-day1) |
| 🐳☸️ | **2** | Docker Completion & Kubernetes Foundations | 2.1 – 2.6 | 4 h 15 | [`labs/docker-day2`](labs/docker-day2) |
| ☸️ | **3** | Kubernetes Workloads & Application Networking | 3.1 – 3.6 | 4 h 10 | [`labs/k8s-day3`](labs/k8s-day3) |
| ☸️ | **4** | Kubernetes Storage, Security & Operations | 4.1 – 4.9 | 6 h 10 | [`labs/k8s-day4`](labs/k8s-day4) |
| 🏢 | **5** | Mirantis Kubernetes Engine 4 | 5.1 – 5.6 | 4 h 25 | [`labs/mke-day5`](labs/mke-day5) |

Every day has a **📘 study guide** (concepts, diagrams, knowledge checks with answers) and a **🧪 lab guide** (steps, results, solutions and clean-up), both in [`docs/`](docs). Lab times don't include each day's short setup.

### 🧳 One app through the whole course

| Day | What happens to tripbook |
| :---: | --- |
| 1 | `tripbook:1.0` is a small Python web app built from `ubuntu:24.04`. `tripbook:1.1` adds a clean stop signal, a health check and labels. |
| 2 | Its data moves to a named volume and it joins a user-defined network. You push it to Docker Hub and a private registry, then run it on your new cluster. |
| 3 | tripbook 2 is one image with two roles (web and API) plus Redis. Versions `2.0` and `2.1` are rolled out, rolled back and probed behind Services and Ingress. |
| 4 | The three tiers get storage, configuration and Secrets, NetworkPolicies and a Helm chart with hooks and a test. |
| 5 | On MKE it runs behind Envoy Gateway with a 90/10 weighted canary and TLS, and gets its own support-bundle analyzers. |

---

<a id="day1"></a>
<p align="center">
  <img src="assets/day1.svg" alt="Day 1: Docker Fundamentals and Container Management. Install Docker, run containers through their lifecycle, build your own images." width="100%">
</p>

**Study guide:** introduction to Docker (namespaces, cgroups, layers) · installation and configuration · managing the container lifecycle · images and Dockerfiles.

<details>
<summary><b>🧪 Labs 1.1 – 1.5</b> (3 h 15 min) · one Ubuntu 24.04 VM</summary>

| Lab | Title | What you do | ⏱️ |
| --- | --- | --- | :---: |
| 1.1 | Install and configure Docker Engine | Install from Docker's apt repository, run `docker` without root safely, set log rotation, and see that a container is an isolated Linux process | 40 min |
| 1.2 | The container lifecycle | Move a container through every state, find out why `docker stop` is slow for some apps and fix it, and work inside a running container | 40 min |
| 1.3 | Metrics, limits, ports and restart policies | Set CPU, memory and PID limits and watch them work, change them live, publish ports safely, and use restart policies | 35 min |
| 1.4 | Working with images | Pull, inspect, tag, save and load images, and move one to another host without a registry | 30 min |
| 1.5 | Dockerfiles: build, commit, export, import | Shell vs exec form, `CMD` vs `ENTRYPOINT`, `COPY` vs `ADD`, cache order, and a `tripbook:1.1` with a health check | 50 min |

</details>

<a id="day2"></a>
<p align="center">
  <img src="assets/day2.svg" alt="Day 2: Docker Completion and Kubernetes Foundations. Volumes, networks and registries, then a kubeadm cluster from bare Ubuntu machines." width="100%">
</p>

**Study guide:** Docker volume management · Docker networking · image publishing and registries · Kubernetes introduction · Kubernetes architecture · cluster setup and validation.

<details>
<summary><b>🧪 Labs 2.1 – 2.6</b> (4 h 15 min) · the Docker VM, then three new VMs: <code>cp1</code>, <code>worker1</code>, <code>worker2</code></summary>

| Lab | Title | What you do | ⏱️ |
| --- | --- | --- | :---: |
| 2.1 | Volumes | Keep data in a named volume, protect it with a read-only mount, compare bind and tmpfs mounts, then back up, restore and copy | 45 min |
| 2.2 | Networking | See why the default bridge has no DNS by name, build a user-defined network, and try the host and none drivers | 40 min |
| 2.3 | Registries | Push to Docker Hub with a token, run your own registry, and reach it from other hosts | 45 min |
| 2.4 | Prepare the Kubernetes nodes | Swap, kernel settings, containerd with the systemd cgroup driver, and kubeadm, kubelet and kubectl, by hand and by script | 40 min |
| 2.5 | Initialise the control plane | Run `kubeadm init`, find every component and certificate, and install Calico | 45 min |
| 2.6 | Join the workers and validate the cluster | Join the workers, validate end to end, and run your Docker Hub image on the cluster | 40 min |

</details>

<a id="day3"></a>
<p align="center">
  <img src="assets/day3.svg" alt="Day 3: Kubernetes Workloads and Application Networking. Pods, Services, Ingress, rollouts, Jobs and health probes for a three-tier app." width="100%">
</p>

**Study guide:** Pods and kubectl · networking and Services · application lifecycle management · application health.

<details>
<summary><b>🧪 Labs 3.1 – 3.6</b> (4 h 10 min) · the Day 2 cluster, plus MetalLB, Helm and Traefik</summary>

| Lab | Title | What you do | ⏱️ |
| --- | --- | --- | :---: |
| 3.1 | Pods and kubectl | Imperative and declarative Pods, every output format, the lifecycle and two kinds of failure, init and native sidecar containers, static Pods | 50 min |
| 3.2 | Services, DNS and port forwarding | All Service types, endpoints that follow readiness, DNS by name, NodePort, port-forward and a MetalLB address | 45 min |
| 3.3 | Ingress | Install Traefik, route two apps by host name through one address, and optionally do the same with Gateway API | 35 min |
| 3.4 | Deployments, rollouts and rollbacks; DaemonSets, Jobs, CronJobs | Scale, roll out without downtime, roll back a broken release, and run per-node agents and batch work | 50 min |
| 3.5 | Deploy a multi-tier application | tripbook as web, API and Redis in its own namespace, wired by Services and a ConfigMap | 35 min |
| 3.6 | Health probes | Startup, readiness and liveness probes, and a badly tuned probe that causes a crash loop | 35 min |

</details>

<a id="day4"></a>
<p align="center">
  <img src="assets/day4.svg" alt="Day 4: Kubernetes Storage, Security and Operations. Storage, config, scheduling, RBAC, NetworkPolicies, HPA, Helm, etcd and upgrades." width="100%">
</p>

**Study guide:** storage and application configuration · scheduling and resource management · security · logging, monitoring and autoscaling · cluster administration · Helm · troubleshooting.

<details>
<summary><b>🧪 Labs 4.1 – 4.9</b> (6 h 10 min) · the same cluster</summary>

| Lab | Title | What you do | ⏱️ |
| --- | --- | --- | :---: |
| 4.1 | Persistent storage | emptyDir and hostPath, a PV by hand and by StorageClass, and data that outlives a Pod | 40 min |
| 4.2 | ConfigMaps and Secrets | Configuration as variables and files, see which one follows a change, and handle a Secret without showing it | 30 min |
| 4.3 | Scheduling | Labels, affinity, taints, LimitRange and ResourceQuota, and reading why a Pod can't be placed | 40 min |
| 4.4 | RBAC | Exactly the right access for a ServiceAccount and for a certificate user, tested from outside and inside a Pod | 35 min |
| 4.5 | NetworkPolicies | Lock down the three-tier shop so that only the paths it needs stay open | 35 min |
| 4.6 | Logs, monitoring and HPA | Logs and events, Metrics Server, and an HPA scaling up and down | 40 min |
| 4.7 | Helm | Repositories, rendering, then install, upgrade, test and roll back a release | 40 min |
| 4.8 | Cluster maintenance | etcd backup and restore, safe node drains, and a one-minor-version upgrade | 50 min |
| 4.9 | Guided troubleshooting | Seven broken workloads and a broken node, `kubectl debug`, and API audit logging | 60 min |

</details>

<a id="day5"></a>
<p align="center">
  <img src="assets/day5.svg" alt="Day 5: Mirantis Kubernetes Engine 4. Deploy MKE 4.2, control access, route with Gateway API, support and troubleshoot." width="100%">
</p>

**Study guide:** MKE architecture · deployment and configuration · access control · networking and ingress · support and troubleshooting.

<details>
<summary><b>🧪 Labs 5.1 – 5.6</b> (4 h 25 min, plus 30 min setup) · three new VMs: <code>mke1</code>, <code>mke2</code>, <code>mke3</code></summary>

| Lab | Title | What you do | ⏱️ |
| --- | --- | --- | :---: |
| 5.1 | Deploy MKE | `mkectl init`, the lab topology with a control plane virtual IP, `mkectl apply`, k0s on the nodes, and the Dashboard | 45 min |
| 5.2 | Configure and validate the cluster | Apply your MKE licence, validate systematically, and make a day-two change through `mke4.yaml` | 30 min |
| 5.3 | Access control | Organization, teams, users and grants (including a custom Role), each proven with `kubectl auth can-i` | 45 min |
| 5.4 | L7 networking and ingress | A Gateway on MKE's Envoy Gateway with host, path and header routing, a weighted canary and TLS | 45 min |
| 5.5 | Support dumps | A baseline `mkectl support collect` dump, a check for sensitive data, and a troubleshoot.sh bundle with analyzers | 40 min |
| 5.6 | Troubleshooting scenarios | Four broken workloads and a worker that goes quiet, diagnosed from live commands and a fresh dump | 60 min |

</details>

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/day5-architecture.svg" alt="Inside an MKE 4 cluster: hosts, k0s, cluster networking, the MKE control plane, system services and your workloads, with the admin workstation, the virtual IP and support dumps"><br>
      <sub><b>Day 5 · §1</b> · Inside an MKE 4 cluster</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/day5-ingress.svg" alt="Lab 5.4: Gateway tripbook with HTTP and HTTPS listeners; HTTPRoutes send /api to api, X-Canary to web-canary, and / to web 90% and web-canary 10%"><br>
      <sub><b>Lab 5.4</b> · One Gateway, two routes, a weighted canary</sub>
    </td>
  </tr>
</table>

---

<a id="setup"></a>
## 🧰 Lab environment

<p align="center">
  <img src="assets/environments.svg" alt="Lab machines: a Docker VM for Days 1 and 2 (also used for Day 3 builds and as the Day 5 workstation); a kubeadm cluster cp1, worker1 and worker2 for Days 2 to 4; an MKE 4 cluster mke1, mke2 and mke3 with a virtual IP for Day 5." width="100%">
</p>

| | Machines | Size | Used on |
| :---: | --- | --- | --- |
| 🐳 | **Docker VM** (`192.0.2.2`) | 2 vCPU · 4 GB · 20 GB | Days 1–2, image builds on Day 3, admin workstation on Day 5 |
| ☸️ | **kubeadm cluster:** `cp1`, `worker1`, `worker2` (`192.0.2.21`–`.23`) | 2 vCPU · 4 GB · 20 GB each | Days 2–4 |
| 🏢 | **MKE cluster:** `mke1` (manager), `mke2`, `mke3` (`192.0.2.31`–`.33`) and a free virtual IP (`192.0.2.30`) | mke1: 4 vCPU · 16 GB · 60 GB; workers: 2 vCPU · 8 GB · 40 GB | Day 5 |

- 🐧 Every machine runs **Ubuntu 24.04 LTS (x86_64)** with a `sudo` user, SSH access and internet access to the package and image registries that each lab guide lists.
- 🐳 A **Docker Hub account**: you push `tripbook` there on Days 2 and 3 and pull it on later days.
- 🎫 **Your MKE licence** for Day 5, applied in the MKE Dashboard.
- 🌐 Day 3 needs a few **free addresses on your node network** for the MetalLB pool. Day 5 needs one free address for the control plane virtual IP.

> [!NOTE]
> All addresses in the guides come from the documentation range `192.0.2.0/24`. Use your own network's addresses wherever the guides show them.

### 📁 Repository layout

```text
.
├── README.md
├── .gitignore
├── assets/                 # Graphics used by this README
├── docs/
│   ├── day1/               # Docker-Day1-Study-Guide.pdf, Docker-Day1-Lab-Guide.pdf
│   ├── day2/               # Docker-Day2-Study-Guide.pdf, Docker-Day2-Lab-Guide.pdf
│   ├── day3/               # K8s-Day3-Study-Guide.pdf,    K8s-Day3-Lab-Guide.pdf
│   ├── day4/               # K8s-Day4-Study-Guide.pdf,    K8s-Day4-Lab-Guide.pdf
│   └── day5/               # MKE-Day5-Study-Guide.pdf,    MKE-Day5-Lab-Guide.pdf
└── labs/                   # One lab pack per day, each with its own README
    ├── docker-day1/        # tripbook 1.x, Dockerfile exercises, daemon.json
    ├── docker-day2/        # Volume and registry files, node prep, kubeadm config, cluster validation
    ├── k8s-day3/           # tripbook 2 (web, API), Pods, Services, Ingress, rollouts, probes
    ├── k8s-day4/           # Storage, RBAC, NetworkPolicies, HPA, Helm chart, etcd and upgrade tools, trouble/
    └── mke-day5/           # Node and workstation prep, mke4.yaml helper, Gateway API, support bundle, trouble/
```

---

<a id="quickstart"></a>
## 🚀 Quick start

Clone the repo on the machine the day runs on, and copy that day's pack into your home folder. The lab guides assume `~/<pack-name>`.

```bash
git clone https://github.com/vivek9325/docker-kubernetes-training.git
cd docker-kubernetes-training

# 🐳 Day 1 (Docker VM)
cp -r labs/docker-day1 ~/ && cd ~/docker-day1

# 🐳☸️ Day 2: Labs 2.1–2.3 on the Docker VM, Labs 2.4–2.6 on cp1, worker1 and worker2
cp -r labs/docker-day2 ~/ && cd ~/docker-day2

# ☸️ Day 3: build tripbook 2 on the Docker VM, run the labs on cp1
cp -r labs/k8s-day3 ~/ && cd ~/k8s-day3 && bin/set-id.sh <your-docker-id>

# ☸️ Day 4 (cp1)
cp -r labs/k8s-day4 ~/ && cd ~/k8s-day4 && bin/set-id.sh <your-docker-id>

# 🏢 Day 5 (the admin workstation)
cp -r labs/mke-day5 ~/ && cd ~/mke-day5 && bin/set-id.sh <your-docker-id>
```

Then open that day's lab guide in [`docs/`](docs) and start with its **Setup** section. At the end of every lab, run the read-only checker:

```bash
bin/check.sh 3.2      # any lab number, or: bin/check.sh all
```

Each line is `PASS` or `FAIL` (Day 2 also prints `WARN`), and every `FAIL` comes with a hint. Each pack's `bin/cleanup.sh` removes that day's lab objects when you're done.

---

<a id="safety"></a>
## 🛡️ Safety and secrets

> [!WARNING]
> **Lab-only secrets, never committed.** Type tokens and passwords at a `read -rs` prompt and pass them with `--password-stdin`. Never put them on the command line, in files, in chat or in screenshots. The MKE licence is applied in the Dashboard and never goes into `mke4.yaml`.

- 🙈 The root `.gitignore` and each pack's own `.gitignore` keep `.env` files, kubeconfigs, keys, certificates, licence files, etcd snapshots, support dumps and archives out of Git. **Check `git status` before every commit.**
- 🗄️ An **etcd snapshot holds every Secret** in the cluster, and a **support dump** holds cluster configuration and logs. Keep them private (`chmod 600`) and delete them when you're done.
- ⚠️ `ops/etcd-restore.sh` replaces the whole cluster state, and `mkectl reset` removes MKE completely. Use them on **lab clusters only**.
- 🧪 Passwordless `sudo`, self-signed certificates and `--kubelet-insecure-tls` are **lab shortcuts**, not production settings.
- 🎭 **Everything is invented:** `example.com` names, documentation addresses (`192.0.2.0/24`) and sample data.

### 📖 How to read the guides

- 🟦 **Expected output:** real output, captured by running the lab. Yours should match, apart from IDs, times and sizes.
- 🟪 **Illustration:** the shape of the output, where it depends on your machines (cluster names, ages, addresses, platform messages).
- ❓ Every study guide section ends with a knowledge check, with answers at the back. Lab solutions, troubleshooting tips and clean-up steps are in each lab guide's appendix.

### 🔢 Versions

| Component | Version | Day |
| --- | --- | :---: |
| Ubuntu | 24.04 LTS | 1–5 |
| Docker Engine (CE) | 29 | 1–2 |
| Kubernetes (kubeadm) | 1.37, upgraded to 1.38 in Lab 4.8 | 2–4 |
| containerd | 2 (from Docker's apt repository) | 2–4 |
| Calico | 3.33.1 | 2–4 |
| MetalLB | 0.16.2 | 3–4 |
| Traefik | 3.8.1 (Helm chart 43.2.0) | 3–4 |
| Gateway API | 1.7.0 (Day 3); v1 resources on MKE's Envoy Gateway (Day 5) | 3, 5 |
| Helm | 4 | 3–4 |
| etcd | 3.7.0 (as deployed by kubeadm 1.37) | 4 |
| Metrics Server · local-path-provisioner | 0.9.1 · 0.0.38 | 4 |
| Mirantis Kubernetes Engine | 4.2.2 with mkectl v4.2.2 (Kubernetes 1.35 on k0s) | 5 |
| Redis · BusyBox | 7.4 · 1.36 | 3–5 |

---

<a id="author"></a>
## 👨‍🏫 Author

<table>
  <tr>
    <td valign="middle">
      <h3>Vivek Arora</h3>
      <b>Corporate Trainer, Author &amp; Consultant</b> · StackMaster Tech, Bengaluru<br>
      Cloud · Data Engineering · Observability · SRE · DevSecOps · Generative AI<br><br>
      <a href="https://www.linkedin.com/in/vivek11arora"><img src="https://img.shields.io/badge/LinkedIn-vivek11arora-0A66C2?style=for-the-badge" alt="LinkedIn"></a>
      <a href="https://www.youtube.com/@StackMasterTech"><img src="https://img.shields.io/badge/YouTube-StackMasterTech-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="YouTube"></a>
      <a href="https://github.com/vivek9325"><img src="https://img.shields.io/badge/GitHub-vivek9325-181717?style=for-the-badge&logo=github&logoColor=white" alt="GitHub"></a>
      <a href="mailto:vivek9325@gmail.com"><img src="https://img.shields.io/badge/Email-Get%20in%20touch-EA4335?style=for-the-badge&logo=gmail&logoColor=white" alt="Email"></a>
    </td>
  </tr>
</table>

🎓 **Want this course for your team?** Get in touch for corporate delivery, onsite or virtual.

<p align="center">
  <b>⭐ If this material helped you, star the repo. It helps others find it.</b>
</p>

---

<sub>© 2026 StackMaster Tech. All rights reserved. Docker is a trademark of Docker, Inc. Kubernetes is a registered trademark of The Linux Foundation. Mirantis, Mirantis Kubernetes Engine and k0s are trademarks of Mirantis, Inc. Calico, MetalLB, Traefik, Helm, Envoy and Redis are trademarks of their respective owners. This course is independent and not endorsed by them.</sub>
