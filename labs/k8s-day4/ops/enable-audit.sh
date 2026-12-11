#!/usr/bin/env bash
# Turn on API audit logging on a kubeadm control-plane node (cp1). Keeps a backup of the manifest.
#   sudo ops/enable-audit.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
here="$(cd "$(dirname "$0")" && pwd)"
m=/etc/kubernetes/manifests/kube-apiserver.yaml
grep -q -- '--audit-policy-file' "$m" && { echo "audit logging is already configured in $m"; exit 0; }
install -d -m 0755 /etc/kubernetes/audit /var/log/kubernetes/audit
install -m 0644 "$here/audit-policy.yaml" /etc/kubernetes/audit/policy.yaml
# Back up OUTSIDE the manifests folder: the kubelet would try to run a second copy from there.
cp "$m" "/root/kube-apiserver.yaml.$(date +%Y%m%d-%H%M%S).bak"
python3 - "$m" <<'PY'
import sys
path = sys.argv[1]
lines = open(path).read().split("\n")
flags = ["    - --audit-policy-file=/etc/kubernetes/audit/policy.yaml",
         "    - --audit-log-path=/var/log/kubernetes/audit/audit.log",
         "    - --audit-log-maxsize=50",
         "    - --audit-log-maxbackup=3",
         "    - --audit-log-maxage=7"]
mounts = ["    - mountPath: /etc/kubernetes/audit", "      name: audit-policy", "      readOnly: true",
          "    - mountPath: /var/log/kubernetes/audit", "      name: audit-log"]
vols = ["  - hostPath:", "      path: /etc/kubernetes/audit", "      type: DirectoryOrCreate", "    name: audit-policy",
        "  - hostPath:", "      path: /var/log/kubernetes/audit", "      type: DirectoryOrCreate", "    name: audit-log"]
def after(marker, new):
    i = lines.index(marker)          # ValueError (and no change) if the layout is not kubeadm's
    lines[i + 1:i + 1] = new
after("    - kube-apiserver", flags)
after("    volumeMounts:", mounts)
after("  volumes:", vols)
open(path, "w").write("\n".join(lines))
PY
echo "Updated $m. The kubelet restarts the API server by itself; give it a minute, then:"
echo "  kubectl get --raw /readyz; sudo tail -n 3 /var/log/kubernetes/audit/audit.log"
