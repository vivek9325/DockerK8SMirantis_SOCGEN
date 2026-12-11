#!/usr/bin/env bash
# Lab 4.4: create a client-certificate user signed by the cluster CA, and a kubeconfig for it.
#   bin/make-user.sh <user> [group]          e.g. bin/make-user.sh maya dev-team
# Writes ~/day4-users/<user>.key and <user>.kubeconfig (mode 600). Lab-only credentials: never commit them.
set -euo pipefail
user="${1:?usage: bin/make-user.sh <user> [group]}"
group="${2:-}"
dir="$HOME/day4-users"
install -d -m 0700 "$dir"
subj="/CN=${user}"; [ -n "$group" ] && subj="${subj}/O=${group}"
umask 077
openssl req -new -newkey rsa:3072 -nodes -keyout "$dir/$user.key" -subj "$subj" -out "$dir/$user.csr" 2>/dev/null
echo "Key and CSR created for subject ${subj}"
kubectl apply -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: ${user}
spec:
  request: $(base64 -w0 < "$dir/$user.csr")
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages: [client auth]
YAML
kubectl certificate approve "$user"
for _ in $(seq 1 15); do
  cert=$(kubectl get csr "$user" -o jsonpath='{.status.certificate}')
  [ -n "$cert" ] && break; sleep 1
done
[ -n "$cert" ] || { echo "the CSR was not signed; check: kubectl describe csr $user"; exit 1; }
echo "$cert" | base64 -d > "$dir/$user.crt"
openssl x509 -in "$dir/$user.crt" -noout -subject -enddate
server=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
kubectl config view --raw --minify -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 -d > "$dir/ca.crt"
kc="$dir/$user.kubeconfig"
rm -f "$kc"
KUBECONFIG="$kc" kubectl config set-cluster day4 --server="$server" --certificate-authority="$dir/ca.crt" --embed-certs=true >/dev/null
KUBECONFIG="$kc" kubectl config set-credentials "$user" --client-certificate="$dir/$user.crt" --client-key="$dir/$user.key" --embed-certs=true >/dev/null
KUBECONFIG="$kc" kubectl config set-context "$user@day4" --cluster=day4 --user="$user" --namespace=day4 >/dev/null
KUBECONFIG="$kc" kubectl config use-context "$user@day4" >/dev/null
rm -f "$dir/$user.csr"
chmod 600 "$kc"
echo "Kubeconfig: $kc   Try: kubectl --kubeconfig $kc auth whoami"
