#!/usr/bin/env bash
# Docker Day 2 lab checker. Read-only: it inspects and changes nothing.
#   Docker VM:        bin/check.sh 2.1 | 2.2 | 2.3 | docker
#   Kubernetes nodes: bin/check.sh 2.4        (on every node)
#                     bin/check.sh 2.5 | 2.6  (on cp1, as the kubectl user)
set -u
pass=0; fail=0; warn=0
ok()   { printf '  \033[32mPASS\033[0m  %s\n' "$1"; pass=$((pass+1)); }
bad()  { printf '  \033[31mFAIL\033[0m  %s\n' "$1"; [ -n "${2:-}" ] && printf '        hint: %s\n' "$2"; fail=$((fail+1)); }
note() { printf '  \033[33mWARN\033[0m  %s\n' "$1"; [ -n "${2:-}" ] && printf '        hint: %s\n' "$2"; warn=$((warn+1)); }
fmt()  { docker inspect --format "$2" "$1" 2>/dev/null; }
check() { if eval "$1" >/dev/null 2>&1; then ok "$2"; else bad "$2" "${3:-}"; fi; }

lab21() {
  echo "Lab 2.1  Volumes"
  check "docker volume inspect tripdata" "volume tripdata exists" "docker volume create tripdata"
  check "docker run --rm -v tripdata:/d:ro busybox:1.36 grep -q 1005 /d/journeys.json" "tripdata holds the new journey 1005" "Lab 2.1 step 4: docker cp docker/journeys.json ..."
  if [ "$(fmt vol-web '{{.State.Status}}')" = running ]; then ok "container vol-web running"
    [ "$(fmt vol-web '{{range .Mounts}}{{if eq .Destination "/app/site"}}{{.Name}}:{{.RW}}{{end}}{{end}}')" = "tripdata:false" ] \
      && ok "vol-web mounts tripdata read-only on /app/site" || bad "vol-web mounts tripdata read-only on /app/site" "Lab 2.1 step 6"
  else bad "container vol-web running" "Lab 2.1 step 6"; fi
  check "tar -tzf $HOME/lab2/tripdata.tgz | grep -q journeys.json" "~/lab2/tripdata.tgz is a backup of tripdata" "Lab 2.1 step 8"
  check "docker run --rm -v tripdata:/a:ro -v tripdata-restored:/b:ro busybox:1.36 diff -r /a /b" "tripdata-restored matches tripdata" "Lab 2.1 step 9"
}

lab22() {
  echo "Lab 2.2  Networking"
  check "docker network inspect tripnet" "network tripnet exists" "docker network create tripnet"
  for c in api client; do
    [ -n "$(fmt $c '{{if index .NetworkSettings.Networks "tripnet"}}yes{{end}}')" ] && [ "$(fmt $c '{{.State.Status}}')" = running ] \
      && ok "$c running on tripnet" || bad "$c running on tripnet" "Lab 2.2 step 3"; done
  check "docker exec client wget -qO- -T 3 http://api:8080/health" "client reaches api by name" "is api running on tripnet?"
  [ "$(fmt api '{{json .NetworkSettings.Ports}}')" = "{}" ] || [ "$(fmt api '{{json .HostConfig.PortBindings}}')" = "{}" ] \
    && ok "api publishes no port (private to tripnet)" || bad "api publishes no port (private to tripnet)" "run api without -p"
}

lab23() {
  echo "Lab 2.3  Registries"
  [ "$(fmt registry '{{.State.Status}}')" = running ] && ok "container registry running" || bad "container registry running" "Lab 2.3 step 5"
  [ "$(fmt registry '{{.HostConfig.RestartPolicy.Name}}')" = always ] && ok "registry restarts always" || bad "registry restarts always" "--restart always"
  [ -n "$(fmt registry '{{range .Mounts}}{{if eq .Name "registry-data"}}yes{{end}}{{end}}')" ] && ok "registry stores data in volume registry-data" || bad "registry stores data in volume registry-data" "-v registry-data:/var/lib/registry"
  check "curl -fs http://localhost:5000/v2/travel/tripbook/tags/list | grep -q '\"1.1\"'" "registry holds travel/tripbook:1.1" "docker push localhost:5000/travel/tripbook:1.1"
  ip=$(hostname -I | awk '{print $1}')
  check "docker info --format '{{range \$k, \$v := .RegistryConfig.IndexConfigs}}{{\$k}} {{end}}' | grep -q '$ip:5000'" "daemon trusts $ip:5000 as an insecure registry" "Lab 2.3 step 8"
  if grep -q '"https://index.docker.io/v1/"' "$HOME/.docker/config.json" 2>/dev/null; then ok "logged in to Docker Hub"; else note "not logged in to Docker Hub" "Lab 2.3 part A; skip if you have no account"; fi
  if docker images --format '{{.Repository}}:{{.Tag}}' | grep -vE '^(localhost|[0-9.]+):' | grep -qE '^[a-z0-9._-]+/tripbook:1\.1$'; then ok "tripbook:1.1 tagged for a Docker Hub namespace"; else note "no <your-id>/tripbook:1.1 tag" "Lab 2.3 step 3"; fi
}

lab24() {
  echo "Lab 2.4  Node preparation ($(hostname))"
  [ "$(stat -fc %T /sys/fs/cgroup)" = cgroup2fs ] && ok "cgroup v2" || bad "cgroup v2" "use Ubuntu 22.04 or later"
  [ -z "$(swapon --show --noheadings)" ] && ok "swap off" || bad "swap off" "sudo swapoff -a; comment the swap line in /etc/fstab"
  [ "$(sysctl -n net.ipv4.ip_forward)" = 1 ] && ok "IPv4 forwarding on" || bad "IPv4 forwarding on" "/etc/sysctl.d/k8s.conf"
  systemctl is-active -q containerd 2>/dev/null && ok "containerd running" || bad "containerd running" "sudo systemctl restart containerd"
  grep -q 'SystemdCgroup = true' /etc/containerd/config.toml 2>/dev/null && ok "containerd uses the systemd cgroup driver" || bad "containerd uses the systemd cgroup driver" "Lab 2.4 step 4"
  grep -q '"cri"' /etc/containerd/config.toml 2>/dev/null && bad "CRI plugin enabled" "regenerate: containerd config default" || ok "CRI plugin enabled"
  for p in kubelet kubeadm kubectl; do
    v=$(dpkg-query -W -f '${Version}' "$p" 2>/dev/null)
    case "$v" in 1.37.*) ok "$p $v installed";; *) bad "$p 1.37 installed (found '${v:-none}')" "Lab 2.4 step 5";; esac
  done
  [ "$(apt-mark showhold | grep -cE '^(kubelet|kubeadm|kubectl)$')" = 3 ] && ok "kube packages held" || bad "kube packages held" "sudo apt-mark hold kubelet kubeadm kubectl"
}

lab25() {
  echo "Lab 2.5  Control plane"
  kubectl version >/dev/null 2>&1 || { bad "kubectl reaches the API server" "copy admin.conf to ~/.kube/config (Lab 2.5 step 4)"; return; }
  ok "kubectl reaches the API server"
  [ "$(stat -c %a "$HOME/.kube/config")" = 600 ] && ok "~/.kube/config is mode 600" || bad "~/.kube/config is mode 600" "chmod 600 ~/.kube/config"
  cp=$(kubectl get nodes -l node-role.kubernetes.io/control-plane --no-headers 2>/dev/null)
  echo "$cp" | grep -q ' Ready ' && ok "control plane node Ready" || bad "control plane node Ready" "is Calico installed? kubectl get pods -n calico-system"
  for c in kube-apiserver etcd kube-scheduler kube-controller-manager; do
    kubectl -n kube-system get pods -l component=$c --no-headers 2>/dev/null | grep -q Running && ok "$c Running" || bad "$c Running"; done
  kubectl -n kube-system get pods -l k8s-app=kube-dns --no-headers 2>/dev/null | grep -q Running && ok "CoreDNS Running" || bad "CoreDNS Running" "needs the network add-on"
  [ "$(kubectl get tigerastatus --no-headers 2>/dev/null | awk '$2=="True"' | wc -l)" -ge 1 ] && \
    [ "$(kubectl get tigerastatus --no-headers 2>/dev/null | awk '$2!="True"' | wc -l)" -eq 0 ] && ok "Calico AVAILABLE" || bad "Calico AVAILABLE" "kubectl get tigerastatus"
  [ "$(kubectl -n kube-system get cm kube-proxy -o jsonpath='{.data.config\.conf}' | awk '/^mode:/{print $2}')" = iptables ] && ok "kube-proxy mode set explicitly (iptables)" || bad "kube-proxy mode set explicitly" "use k8s/kubeadm-config.yaml"
}

lab26() {
  echo "Lab 2.6  Workers and validation"
  kubectl version >/dev/null 2>&1 || { bad "kubectl reaches the API server"; return; }
  n=$(kubectl get nodes --no-headers | wc -l); r=$(kubectl get nodes --no-headers | awk '$2=="Ready"' | wc -l)
  [ "$n" -ge 3 ] && ok "$n nodes joined" || bad "$n nodes joined (want 3)" "kubeadm join on worker1 and worker2"
  [ "$r" -eq "$n" ] && ok "all nodes Ready" || bad "$r of $n nodes Ready"
  for w in worker1 worker2; do
    kubectl get node "$w" >/dev/null 2>&1 && ok "$w registered" || bad "$w registered" "node names come from each VM's hostname"; done
  [ "$(kubectl get pods -A --no-headers | awk '$4!="Running" && $4!="Completed"' | wc -l)" -eq 0 ] && ok "every Pod Running" || bad "every Pod Running" "kubectl get pods -A | grep -v Running"
}

case "${1:-}" in
  2.1) lab21 ;; 2.2) lab22 ;; 2.3) lab23 ;; docker) lab21; lab22; lab23 ;;
  2.4) lab24 ;; 2.5) lab25 ;; 2.6) lab26 ;;
  *) echo "usage: $0 2.1|2.2|2.3|docker|2.4|2.5|2.6"; exit 2 ;;
esac
echo; echo "$pass passed, $fail failed, $warn warnings"
[ "$fail" -eq 0 ]
