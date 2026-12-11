#!/usr/bin/env bash
# Fill in the lab values in an mke4.yaml produced by "mkectl init". Keeps a copy as mke4.yaml.orig.
#   mke/configure-mke4.sh mke4.yaml <ssh-user> [ssh-key]
# Sets: three hosts (mke1 controller+worker; mke2, mke3 worker), the external address,
# the control plane load balancer (CPLB) virtual IP and the management ingress HTTPS node port.
set -euo pipefail
file="${1:?usage: mke/configure-mke4.sh mke4.yaml <ssh-user> [ssh-key]}"
user="${2:?give the SSH user that exists on mke1, mke2 and mke3}"
key="${3:-$HOME/.ssh/id_ed25519}"
VIP="${VIP:-192.0.2.30}"; PREFIX="${PREFIX:-24}"; VRID="${VRID:-30}"; HTTPS_PORT="${HTTPS_PORT:-33001}"
command -v yq >/dev/null || { echo "yq is missing: run prep/workstation-prep.sh"; exit 1; }
[ -f "$key" ] || { echo "no SSH key at $key"; exit 1; }
cp "$file" "$file.orig"

# mkectl init writes an MkeConfig object; most settings live under .spec
root='.spec'; [ "$(yq '.spec | type' "$file")" = '!!map' ] || root=''
hosts="$root.hosts";  [ "$(yq "$hosts | type" "$file")" = '!!seq' ] || hosts='.hosts'
[ "$(yq "$hosts | type" "$file")" = '!!seq' ] || { echo "no hosts list found in $file: edit it by hand (see the Lab Guide)"; exit 1; }

export U="$user" K="$key" VIP PREFIX VRID HTTPS_PORT
yq -i "$hosts = [
  {\"role\": \"controller+worker\", \"ssh\": {\"address\": \"192.0.2.31\", \"user\": strenv(U), \"port\": 22, \"keyPath\": strenv(K)}},
  {\"role\": \"worker\",            \"ssh\": {\"address\": \"192.0.2.32\", \"user\": strenv(U), \"port\": 22, \"keyPath\": strenv(K)}},
  {\"role\": \"worker\",            \"ssh\": {\"address\": \"192.0.2.33\", \"user\": strenv(U), \"port\": 22, \"keyPath\": strenv(K)}}
]" "$file"
yq -i "$root.apiServer.externalAddress = \"mke.example.com:\" + strenv(HTTPS_PORT)" "$file"
yq -i "$root.gatewayMKEIngress.nodePorts.https = (strenv(HTTPS_PORT) | tonumber)" "$file"
yq -i "$root.network.controlPlaneLoadBalancing.enabled = true |
       $root.network.controlPlaneLoadBalancing.virtualIPs = [strenv(VIP) + \"/\" + strenv(PREFIX)] |
       $root.network.controlPlaneLoadBalancing.virtualRouterID = (strenv(VRID) | tonumber)" "$file"

echo "Changed lines (diff $file.orig $file):"
diff -u "$file.orig" "$file" || true
