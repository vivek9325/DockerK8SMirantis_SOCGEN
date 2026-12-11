#!/usr/bin/env bash
# Prepare an Ubuntu 24.04 machine to be a Kubernetes node (control plane or worker).
# Run on EVERY node:  sudo ./node-prep.sh        (K8S_MINOR=1.37 by default)
# Installs containerd (from Docker's apt repository) with the systemd cgroup driver,
# and kubelet, kubeadm and kubectl from pkgs.k8s.io, held at one minor version.
set -euo pipefail
K8S_MINOR="${K8S_MINOR:-1.37}"
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
step() { printf '\n==> %s\n' "$*"; }

step "Checking the machine"
. /etc/os-release; echo "OS: $PRETTY_NAME"
[ "$(stat -fc %T /sys/fs/cgroup)" = cgroup2fs ] || { echo "cgroup v2 is required (kubelet 1.35+ refuses cgroup v1)"; exit 1; }
echo "cgroup v2: yes   CPUs: $(nproc)   memory: $(free -m | awk '/Mem:/{print $2}') MB   hostname: $(hostname)"

step "Turning swap off, now and after reboot"
swapoff -a
sed -ri '/\sswap\s/s/^#?/#/' /etc/fstab
systemctl mask --now swap.target >/dev/null 2>&1 || true

step "Enabling IPv4 forwarding"
echo 'net.ipv4.ip_forward = 1' > /etc/sysctl.d/k8s.conf
sysctl --system >/dev/null
sysctl net.ipv4.ip_forward

step "Installing containerd from Docker's apt repository"
apt-get update -q
apt-get install -y -q ca-certificates curl gpg
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
cat > /etc/apt/sources.list.d/docker.sources <<EOT
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME:-$VERSION_CODENAME}
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOT
apt-get update -q
apt-get install -y -q containerd.io

step "Configuring containerd: CRI plugin on, systemd cgroup driver"
mkdir -p /etc/containerd
containerd config default > /etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
grep -q 'SystemdCgroup = true' /etc/containerd/config.toml || { echo "SystemdCgroup not set"; exit 1; }
systemctl restart containerd
systemctl enable containerd >/dev/null

step "Installing kubelet, kubeadm and kubectl ${K8S_MINOR} from pkgs.k8s.io"
curl -fsSL "https://pkgs.k8s.io/core:/stable:/v${K8S_MINOR}/deb/Release.key" | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v${K8S_MINOR}/deb/ /" > /etc/apt/sources.list.d/kubernetes.list
apt-get update -q
apt-get install -y -q kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl
systemctl enable --now kubelet

step "Pointing crictl at containerd"
echo 'runtime-endpoint: unix:///run/containerd/containerd.sock' > /etc/crictl.yaml

step "Done"
echo "containerd: $(containerd --version | awk '{print $3}')"
echo "kubeadm:    $(kubeadm version -o short)"
echo "kubelet:    $(kubelet --version | awk '{print $2}')"
echo "kubectl:    $(kubectl version --client -o yaml | awk '/gitVersion/{print $2; exit}')"
echo "The kubelet restarts every few seconds until kubeadm init or join configures it; that is expected."
