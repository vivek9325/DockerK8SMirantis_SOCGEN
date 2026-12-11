#!/usr/bin/env bash
# Create a self-signed certificate for a lab host name and store it as a TLS Secret.
# The private key exists only in a temporary folder and is deleted afterwards. Lab use only.
#   bin/mkcert-lab.sh <secret-name> <host-name> [namespace]     (namespace default: tripbook-gw)
set -euo pipefail
name="${1:?usage: bin/mkcert-lab.sh <secret-name> <host-name> [namespace]}"
host="${2:?give the host name, e.g. secure.tripbook.example.com}"
ns="${3:-tripbook-gw}"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
umask 077
openssl req -x509 -nodes -newkey rsa:2048 -days 30 -subj "/CN=${host}" \
  -addext "subjectAltName=DNS:${host}" -keyout "$tmp/tls.key" -out "$tmp/tls.crt" 2>/dev/null
kubectl -n "$ns" create secret tls "$name" --cert="$tmp/tls.crt" --key="$tmp/tls.key"
openssl x509 -in "$tmp/tls.crt" -noout -subject -enddate
echo "Secret $ns/$name created; the key file has been removed from this machine."
