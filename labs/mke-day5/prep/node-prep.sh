#!/usr/bin/env bash
# Prepare one MKE 4 node (Ubuntu 24.04). Run on mke1, mke2 and mke3:
#   sudo prep/node-prep.sh manager      (mke1)
#   sudo prep/node-prep.sh worker       (mke2, mke3)
set -euo pipefail
role="${1:?usage: sudo prep/node-prep.sh manager|worker}"
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
here="$(cd "$(dirname "$0")" && pwd)"
ok()   { printf '  ok    %s\n' "$1"; }
warn() { printf '  WARN  %s\n' "$1"; }
fail() { printf '  FAIL  %s\n' "$1"; bad=1; }
bad=0
echo "Checking $(hostname) as a $role node"

# Operating system, architecture and cgroups (MKE 4.2: x86_64, cgroups v2 on every node)
. /etc/os-release
[[ "$ID" = ubuntu && "$VERSION_ID" =~ ^(22.04|24.04|26.04)$ ]] && ok "OS $PRETTY_NAME" || fail "OS $PRETTY_NAME is not a supported Ubuntu release"
[ "$(uname -m)" = x86_64 ] && ok "architecture x86_64" || fail "architecture $(uname -m): MKE 4 needs x86_64"
[ "$(stat -fc %T /sys/fs/cgroup)" = cgroup2fs ] && ok "cgroups v2" || fail "cgroups v1: MKE 4.2 needs cgroups v2"

# CPU and memory minimums: managers 4 vCPU / 16 GB, workers 2 vCPU / 8 GB
cpus=$(nproc); mem_gb=$(( $(awk '/MemTotal/ {print $2}' /proc/meminfo) / 1000 / 1000 ))
if [ "$role" = manager ]; then need_cpu=4; need_mem=16; else need_cpu=2; need_mem=8; fi
[ "$cpus" -ge "$need_cpu" ] && ok "$cpus vCPU (need $need_cpu)" || fail "$cpus vCPU, need $need_cpu"
# MemTotal is a little under the installed size, so allow 10% slack.
[ "$mem_gb" -ge $(( need_mem * 9 / 10 )) ] && ok "about $mem_gb GB RAM (need $need_mem)" || fail "about $mem_gb GB RAM, need $need_mem"

# inotify limits: mkectl apply refuses nodes below these values
cat > /etc/sysctl.d/99-mke-inotify.conf <<'SYSCTL'
fs.inotify.max_user_instances = 8192
fs.inotify.max_user_watches = 524288
SYSCTL
sysctl --system >/dev/null
ok "inotify: instances $(sysctl -n fs.inotify.max_user_instances), watches $(sysctl -n fs.inotify.max_user_watches)"

# Swap off (the kubelet expects it)
if [ -n "$(swapon --show)" ]; then
  swapoff -a; sed -i -E 's@^([^#].*\sswap\s.*)$@# \1   # disabled for MKE@' /etc/fstab; ok "swap turned off"
else ok "no swap"; fi

# firewalld must not be active or enabled; ufw should be inactive in this lab
if systemctl list-unit-files firewalld.service >/dev/null 2>&1 && systemctl is-enabled --quiet firewalld 2>/dev/null; then
  systemctl disable --now firewalld; ok "firewalld stopped and disabled"
else ok "firewalld not in use"; fi
if command -v ufw >/dev/null && ufw status | grep -q 'Status: active'; then
  warn "ufw is active: open the MKE ports or run 'sudo ufw disable' for this lab"
else ok "ufw inactive"; fi

# Time must agree across nodes (certificates and etcd)
timedatectl show -p NTPSynchronized --value | grep -q yes && ok "clock synchronised" || warn "clock not synchronised (check systemd-timesyncd)"

# Lab names
while read -r ip name _; do
  [[ -z "$ip" || "$ip" = \#* ]] && continue
  grep -qE "^${ip}[[:space:]]+${name}\b" /etc/hosts || echo "$ip $name" >> /etc/hosts
done < "$here/hosts.txt"
ok "lab names in /etc/hosts"

[ "$bad" -eq 0 ] && echo "Node ready for MKE 4." || { echo "Fix the FAIL lines before you install."; exit 1; }
