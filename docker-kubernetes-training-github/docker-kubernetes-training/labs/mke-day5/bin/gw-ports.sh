#!/usr/bin/env bash
# Print the node ports of a Gateway's Envoy proxy Service, as shell variables:
#   eval "$(bin/gw-ports.sh [gateway] [namespace])"     then use $NODE, $HTTP_PORT, $HTTPS_PORT
set -euo pipefail
gw="${1:-tripbook}"; ns="${2:-tripbook-gw}"
sel="gateway.envoyproxy.io/owning-gateway-name=${gw},gateway.envoyproxy.io/owning-gateway-namespace=${ns}"
svc=$(kubectl get svc -A -l "$sel" -o jsonpath='{.items[0].metadata.namespace}/{.items[0].metadata.name}' 2>/dev/null || true)
[ -n "${svc#/}" ] || { echo "echo 'No Envoy Service found for Gateway $ns/$gw yet' >&2"; exit 1; }
http=$(kubectl get svc -n "${svc%/*}" "${svc#*/}" -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
https=$(kubectl get svc -n "${svc%/*}" "${svc#*/}" -o jsonpath='{.spec.ports[?(@.port==443)].nodePort}')
echo "NODE=192.0.2.32; HTTP_PORT=${http:-none}; HTTPS_PORT=${https:-none}; ENVOY_SVC=${svc}"
