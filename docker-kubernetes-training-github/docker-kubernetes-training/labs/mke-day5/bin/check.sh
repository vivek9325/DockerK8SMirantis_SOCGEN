#!/usr/bin/env bash
# Day 5 lab checker. Run on the admin workstation with the MKE kubeconfig active. Read-only.
#   bin/check.sh 5.1 | 5.2 | ... | 5.6 | all
set -u
cd "$(dirname "$0")/.." || exit 1
pass=0; fail=0
ok()  { printf '  \033[32mPASS\033[0m  %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '  \033[31mFAIL\033[0m  %s\n' "$1"; [ -n "${2:-}" ] && printf '        hint: %s\n' "$2"; fail=$((fail+1)); }
t()   { if eval "$1" >/dev/null 2>&1; then ok "$2"; else bad "$2" "${3:-}"; fi; }
jp()  { kubectl get "$@" 2>/dev/null; }
avail() { a=$(jp deploy "$1" -n "$2" -o jsonpath='{.status.availableReplicas}'); w=$(jp deploy "$1" -n "$2" -o jsonpath='{.spec.replicas}'); [ -n "$a" ] && [ "$a" = "$w" ]; }
cond() { jp "$1" "$2" -n "$3" -o jsonpath="{.status.conditions[?(@.type==\"$4\")].status}"; }
rcond() { jp httproute "$1" -n "$2" -o jsonpath="{.status.parents[0].conditions[?(@.type==\"$3\")].status}"; }
roles_in() { jp rolebindings -n "$1" -o jsonpath='{range .items[*]}{.roleRef.kind}/{.roleRef.name}{"\n"}{end}'; }
gw() { eval "$(bin/gw-ports.sh tripbook 2>/dev/null)"; }
http() { curl -s -m 5 -o /dev/null -w '%{http_code}' "$@"; }

lab51() {
  echo "Lab 5.1  Deploy MKE"
  t "[ \"\$(jp nodes --no-headers | grep -cw Ready)\" -eq 3 ]" "three nodes Ready" "kubectl get nodes; mkectl apply output"
  t "jp nodes -o jsonpath='{.items[*].status.nodeInfo.kubeletVersion}' | grep -q '+k0s'" "nodes run k0s ($(jp nodes -o jsonpath='{.items[0].status.nodeInfo.kubeletVersion}'))"
  t "jp node mke1 --show-labels | grep -q 'node-role.kubernetes.io/control-plane'" "mke1 is the control-plane node"
  t "jp mkeconfig mke -n mke -o name" "MkeConfig mke exists in namespace mke"
  t "[[ \"\$(http -k https://mke.example.com:33001/)\" =~ ^(200|30[1278])\$ ]]" "Dashboard answers at https://mke.example.com:33001" "is mke.example.com in /etc/hosts and the CPLB VIP up?"
}
lab52() {
  echo "Lab 5.2  Configure and validate"
  t "[ -n \"\$(jp mkeconfig mke -n mke -o jsonpath='{.status.licenseStatus}')\" ]" "licence status reported" "Lab 5.2 step 2: apply the licence in the Dashboard"
  t "[ \"\$(jp gatewayclass mke-gateway-ingress -o jsonpath='{.status.conditions[?(@.type==\"Accepted\")].status}')\" = True ]" "GatewayClass mke-gateway-ingress accepted"
  t "timeout 3 bash -c '</dev/tcp/192.0.2.30/33001'" "CPLB virtual IP 192.0.2.30 answers on 33001"
  t "[ -s mke4.yaml ] || [ -s \"\$HOME/mke4.yaml\" ]" "mke4.yaml kept (pack folder or home)" "mkectl config get > ~/mke4.yaml"
}
lab53() {
  echo "Lab 5.3  Access control"
  t "jp role pod-restarter -n team-dev -o name" "Role pod-restarter exists in team-dev" "kubectl apply -f k8s/30-teams.yaml"
  t "roles_in tripbook | grep -qx 'ClusterRole/view'" "a grant gives view in tripbook (organization)" "Lab 5.3 step 5"
  t "roles_in team-dev | grep -qx 'ClusterRole/edit'" "a grant gives edit in team-dev (team dev)" "Lab 5.3 step 6"
  t "roles_in team-qa | grep -qx 'ClusterRole/edit'" "a grant gives edit in team-qa (team qa)" "Lab 5.3 step 6"
  t "roles_in team-dev | grep -qx 'Role/pod-restarter'" "a grant gives pod-restarter in team-dev (team qa)" "Lab 5.3 step 8"
}
lab54() {
  echo "Lab 5.4  L7 networking and ingress"
  for d in redis api web web-canary; do t "avail $d tripbook" "tripbook/$d available" "kubectl apply -f k8s/10-tripbook.yaml"; done
  t "[ \"\$(cond gateway tripbook tripbook-gw Programmed)\" = True ]" "Gateway tripbook programmed" "kubectl describe gateway -n tripbook-gw tripbook"
  t "[ \"\$(rcond www tripbook Accepted)\" = True ] && [ \"\$(rcond secure tripbook Accepted)\" = True ]" "HTTPRoutes www and secure accepted"
  gw
  t "[ \"\$(http --resolve www.tripbook.example.com:\$HTTP_PORT:\$NODE http://www.tripbook.example.com:\$HTTP_PORT/version)\" = 200 ]" "http://www.tripbook.example.com answers (node port ${HTTP_PORT:-?})"
  t "curl -s -m 5 -H 'X-Canary: true' --resolve www.tripbook.example.com:\$HTTP_PORT:\$NODE http://www.tripbook.example.com:\$HTTP_PORT/version | grep -q '\"2.1\"'" "X-Canary: true reaches web-canary 2.1"
  t "curl -s -m 5 -D - -o /dev/null --resolve www.tripbook.example.com:\$HTTP_PORT:\$NODE http://www.tripbook.example.com:\$HTTP_PORT/api/journeys | grep -qi '^x-tripbook-route: api'" "/api is routed to api (response header)"
  t "[ \"\$(http -k --resolve secure.tripbook.example.com:\$HTTPS_PORT:\$NODE https://secure.tripbook.example.com:\$HTTPS_PORT/version)\" = 200 ]" "https://secure.tripbook.example.com answers" "bin/mkcert-lab.sh tripbook-tls secure.tripbook.example.com"
}
lab55() {
  echo "Lab 5.5  Support dumps"
  t "[ -n \"\$(find \"\$HOME/dumps\" -maxdepth 1 -type f \\( -name '*.zip' -o -name '*.tar.gz' -o -name '*.tgz' \\) -mmin -1440 2>/dev/null | head -1)\" ]" "a platform support dump in ~/dumps from the last 24 hours" "mkectl support collect -f mke4.yaml, then move it to ~/dumps"
  t "[ -n \"\$(find \"\$HOME\" -maxdepth 3 -type f -name 'support-bundle-*.tar.gz' -mmin -1440 2>/dev/null | head -1)\" ]" "a tripbook support bundle from the last 24 hours" "kubectl support-bundle support/tripbook-support-bundle.yaml"
}
lab56() {
  echo "Lab 5.6  Troubleshooting"
  t "[ \"\$(rcond promo promo Accepted)\" = True ]" "scenario 1: route promo accepted" "bin/break.sh list"
  t "[ \"\$(rcond deals tripbook ResolvedRefs)\" = True ]" "scenario 2: route deals resolves its backend"
  t "[ \"\$(cond gateway partners tripbook-gw Programmed)\" = True ]" "scenario 3: Gateway partners programmed"
  t "avail reports tripbook" "scenario 4: reports available"
  t "[ \"\$(jp node mke3 -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" = True ]" "node scenario: mke3 Ready" "sudo systemctl start k0sworker (on mke3)"
}
case "${1:-all}" in
  5.1) lab51;; 5.2) lab52;; 5.3) lab53;; 5.4) lab54;; 5.5) lab55;; 5.6) lab56;;
  all) lab51; lab52; lab53; lab54; lab55; lab56;;
  *) echo "usage: bin/check.sh 5.1 ... 5.6 | all"; exit 1;;
esac
echo; echo "passed $pass, failed $fail"
[ "$fail" -eq 0 ]
