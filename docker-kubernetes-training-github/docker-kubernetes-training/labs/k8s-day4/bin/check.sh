#!/usr/bin/env bash
# Day 4 lab checker. Run on cp1 as the kubectl user. Read-only.
#   bin/check.sh 4.1 | 4.2 | ... | 4.9 | all
set -u
cd "$(dirname "$0")/.." || exit 1
pass=0; fail=0
ok()  { printf '  \033[32mPASS\033[0m  %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '  \033[31mFAIL\033[0m  %s\n' "$1"; [ -n "${2:-}" ] && printf '        hint: %s\n' "$2"; fail=$((fail+1)); }
t()   { if eval "$1" >/dev/null 2>&1; then ok "$2"; else bad "$2" "${3:-}"; fi; }
jp()  { kubectl get "$@" 2>/dev/null; }
avail() { a=$(jp deploy "$1" -n "$2" -o jsonpath='{.status.availableReplicas}'); w=$(jp deploy "$1" -n "$2" -o jsonpath='{.spec.replicas}'); [ -n "$a" ] && [ "$a" = "$w" ]; }
phase() { jp pod "$1" -n "$2" -o jsonpath='{.status.phase}'; }
node_of() { jp pod "$1" -n "$2" -o jsonpath='{.spec.nodeName}'; }
can() { [ "$(kubectl auth can-i "$@" 2>/dev/null)" = yes ]; }
pyget() { kubectl -n shop exec "deploy/$1" -c "$1" -- python3 -c "import urllib.request,sys; urllib.request.urlopen(sys.argv[1], timeout=3)" "$2"; }

lab41() {
  echo "Lab 4.1  Persistent storage"
  t "[ \"\$(jp pod scratch -n day4 -o jsonpath='{.status.containerStatuses[*].ready}')\" = 'true true true' ]" "Pod scratch: 3 containers ready (emptyDir)" "kubectl apply -f k8s/10-emptydir.yaml"
  t "[ \"\$(node_of node-files day4)\" = worker1 ] && [ \"\$(phase node-files day4)\" = Running ]" "Pod node-files running on worker1 (hostPath)" "kubectl apply -f k8s/11-hostpath.yaml"
  t "[ \"\$(jp pvc notes -n day4 -o jsonpath='{.spec.volumeName}')\" = pv-worker1-data ]" "PVC notes bound to pv-worker1-data" "did you create /srv/tripbook-data on worker1?"
  t "[ \"\$(jp pv pv-worker1-data -o jsonpath='{.spec.persistentVolumeReclaimPolicy}')\" = Retain ]" "pv-worker1-data reclaim policy Retain"
  t "[ \"\$(node_of notes-writer day4)\" = worker1 ]" "Pod notes-writer placed on worker1 by the PV's node affinity"
  t "[ \"\$(kubectl logs notes-writer -n day4 | grep -c 'note from')\" -ge 2 ]" "notes.txt has notes from more than one Pod (data outlived a Pod)" "Lab 4.1 step 6: delete and re-create notes-writer"
  t "[ \"\$(jp sc local-path -o jsonpath='{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}')\" = true ]" "StorageClass local-path installed and default" "Lab 4.1 steps 7-8"
  t "[ \"\$(jp pvc redis-data -n day4 -o jsonpath='{.status.phase}')\" = Bound ]" "PVC redis-data Bound (dynamic PV)" "kubectl apply -f k8s/13-dynamic-pvc.yaml"
  t "avail redis day4" "Deployment redis available"
}

lab42() {
  echo "Lab 4.2  ConfigMaps and Secrets"
  t "jp cm tripbook-settings -n day4 -o name" "ConfigMap tripbook-settings exists" "kubectl apply -f k8s/20-configmap.yaml"
  t "[ \"\$(phase config-demo day4)\" = Running ]" "Pod config-demo Running"
  t "[ \"\$(jp cm tripbook-settings -n day4 -o jsonpath='{.data.LOG_LEVEL}')\" = debug ]" "LOG_LEVEL changed to debug" "Lab 4.2 step 4"
  t "avail greeter day4" "Deployment greeter available"
  t "[ \"\$(jp secret partner-api -n day4 -o jsonpath='{.type}')\" = Opaque ]" "Secret partner-api exists" "Lab 4.2 step 7"
  t "[ -n \"\$(jp secret partner-api -n day4 -o jsonpath='{.data.token}')\" ] && [ -n \"\$(jp secret partner-api -n day4 -o jsonpath='{.data.username}')\" ]" "Secret partner-api has keys token and username"
  t "[ \"\$(phase secret-demo day4)\" = Running ]" "Pod secret-demo Running" "kubectl apply -f k8s/21-secret-pod.yaml"
  t "[ \"\$(jp cm fares-2026 -n day4 -o jsonpath='{.immutable}')\" = true ]" "ConfigMap fares-2026 is immutable"
}

lab43() {
  echo "Lab 4.3  Scheduling"
  t "[ \"\$(jp node worker1 -o jsonpath='{.metadata.labels.disk}')\" = ssd ]" "worker1 labelled disk=ssd" "kubectl label node worker1 disk=ssd"
  t "[ \"\$(node_of fast-disk day4)\" = worker1 ]" "Pod fast-disk on worker1 (nodeSelector)" "kubectl apply -f k8s/30-nodeselector.yaml"
  nodes=$(jp pods -n day4 -l app.kubernetes.io/name=catalog -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | sort)
  t "[ \"\$(echo '$nodes' | grep -c .)\" -ge 2 ] && [ -z \"\$(echo '$nodes' | uniq -d)\" ] && ! echo '$nodes' | grep -q cp1" "catalog replicas on different worker nodes" "kubectl apply -f k8s/31-affinity.yaml"
  t "jp node worker2 -o jsonpath='{.spec.taints[*].key}={.spec.taints[*].value}:{.spec.taints[*].effect}' | grep -q 'dedicated=batch:NoSchedule'" "worker2 tainted dedicated=batch:NoSchedule" "kubectl taint node worker2 dedicated=batch:NoSchedule"
  t "avail batch-runner day4 && [ -z \"\$(jp pods -n day4 -l app.kubernetes.io/name=batch-runner -o jsonpath='{range .items[*]}{.spec.nodeName}{\"\\n\"}{end}' | grep -v worker2)\" ]" "batch-runner available, all on worker2" "kubectl apply -f k8s/32-taints.yaml"
  t "[ \"\$(jp pods -n quota-demo -l app.kubernetes.io/name=worker -o jsonpath='{.items[0].spec.containers[0].resources.requests.cpu}')\" = 100m ]" "LimitRange filled in requests for quota-demo/worker" "kubectl apply -f k8s/33-resources.yaml"
  t "[ \"\$(jp quota team-budget -n quota-demo -o jsonpath='{.status.used.pods}')\" -ge 1 ]" "ResourceQuota team-budget is counting"
  t "[ \"\$(phase too-big day4)\" = Pending ]" "Pod too-big Pending (Insufficient cpu)" "kubectl apply -f k8s/34-too-big.yaml"
}

lab44() {
  echo "Lab 4.4  RBAC"
  sa=system:serviceaccount:day4:reporter
  t "can list pods -n day4 --as=$sa" "reporter can list Pods in day4" "kubectl apply -f k8s/40-rbac.yaml"
  t "can get pods --subresource=log -n day4 --as=$sa" "reporter can read Pod logs in day4"
  t "! can list secrets -n day4 --as=$sa" "reporter can NOT list Secrets"
  t "! can list pods -n default --as=$sa" "reporter can NOT list Pods in default"
  t "can list nodes --as=$sa" "reporter can list nodes (ClusterRoleBinding)"
  t "[ \"\$(jp csr maya -o jsonpath='{.status.conditions[0].type}')\" = Approved ]" "CSR maya approved" "bin/make-user.sh maya dev-team"
  t "can create deployments -n day4 --as=maya" "maya can create Deployments in day4" "kubectl apply -f k8s/41-user-rbac.yaml"
  t "! can create deployments -n default --as=maya" "maya can NOT create Deployments in default"
  t "can list pods -n day4 --as=alex --as-group=dev-team && ! can delete pods -n day4 --as=alex --as-group=dev-team" "group dev-team can view (not change) day4"
}

lab45() {
  echo "Lab 4.5  NetworkPolicies"
  t "[ \"\$(jp netpol -n shop -o name | wc -l)\" -ge 5 ]" "5 NetworkPolicies in shop" "kubectl apply -f k8s/51-netpol-deny.yaml -f k8s/52-netpol-allow.yaml"
  t "avail web shop && avail api shop && avail redis shop" "shop web, api and redis available" "kubectl apply -f k8s/50-shop.yaml"
  t "pyget web http://api:8081/ready" "web -> api allowed"
  t "pyget api http://web/health; [ \$? -ne 0 ]" "api -> web blocked"
  t "! kubectl -n outside exec intruder -- wget -qO- -T 3 http://web.shop/health" "outside/intruder -> shop/web blocked" "kubectl apply -f k8s/53-netpol-probe.yaml"
  t "! kubectl -n shop exec visitor -- wget -qO- -T 3 http://api:8081/health" "shop/visitor -> api blocked"
  ip=$(jp svc traefik -n traefik -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
  t "curl -fs -m 5 -H 'Host: shop.tripbook.example.com' http://$ip/ | grep -qi tripbook" "Traefik -> shop web allowed (${ip:-no Traefik IP})"
}

lab46() {
  echo "Lab 4.6  Logs, metrics and HPA"
  t "avail metrics-server kube-system" "metrics-server available" "Lab 4.6 step 4"
  t "kubectl top nodes" "kubectl top nodes works"
  t "avail php-apache day4" "Deployment php-apache available" "kubectl apply -f k8s/60-php-apache.yaml"
  t "[ -n \"\$(jp hpa php-apache -n day4 -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}')\" ]" "HPA php-apache reads CPU ($(jp hpa php-apache -n day4 -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}')%)" "kubectl apply -f k8s/61-hpa.yaml; wait a minute"
  t "kubectl events -n day4 --for horizontalpodautoscaler/php-apache | grep -q SuccessfulRescale" "HPA has rescaled at least once" "Lab 4.6 steps 9-11"
}

lab47() {
  echo "Lab 4.7  Helm"
  t "helm version --template '{{.Version}}' | grep -q '^v4\.'" "Helm 4 installed ($(helm version --template '{{.Version}}' 2>/dev/null))" "Lab 4.7 step 1"
  t "helm repo list | grep -q '^traefik'" "repository traefik added"
  t "helm status tripbook -n helm-demo | grep -q 'STATUS: deployed'" "release tripbook deployed in helm-demo" "Lab 4.7 step 7"
  t "[ \"\$(helm history tripbook -n helm-demo 2>/dev/null | tail -n +2 | wc -l)\" -ge 3 ]" "tripbook has at least 3 revisions (install, upgrade, rollback)"
  t "helm history tripbook -n helm-demo | grep -qi 'rollback to'" "a rollback is in the history" "Lab 4.7 step 11"
  t "avail tripbook helm-demo" "Deployment tripbook available"
}

lab48() {
  echo "Lab 4.8  Cluster maintenance"
  t "jp cm canary-before -n day4 -o name" "ConfigMap canary-before is back (restored from the snapshot)" "Lab 4.8 steps 3-8"
  t "! jp cm canary-after -n day4 -o name" "ConfigMap canary-after is gone (made after the snapshot)"
  sv=$(kubectl version -o json 2>/dev/null | grep -oP '"gitVersion": "\K[^"]+' | tail -1)
  t "[ -z \"\$(jp nodes -o jsonpath='{range .items[*]}{.status.nodeInfo.kubeletVersion}{\"\\n\"}{end}' | grep -v '^$sv\$')\" ]" "every kubelet matches the API server version ($sv)"
  t "[ -z \"\$(jp nodes -o jsonpath='{range .items[*]}{.spec.unschedulable}{\"\\n\"}{end}' | grep true)\" ]" "no node left cordoned" "kubectl uncordon <node>"
}

lab49() {
  echo "Lab 4.9  Troubleshooting"
  for d in brochure pricing reports search; do t "avail $d trouble" "scenario: $d available" "bin/break.sh list"; done
  t "[ -n \"\$(jp endpointslices -n trouble -l kubernetes.io/service-name=inventory -o jsonpath='{.items[*].endpoints[*].addresses[0]}')\" ]" "scenario: Service inventory has endpoints"
  t "[ \"\$(phase checkout trouble)\" = Running ]" "scenario: Pod checkout Running"
  t "avail ledger trouble-quota" "scenario: ledger available"
  t "[ \"\$(jp node worker2 -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" = True ]" "worker2 Ready" "sudo systemctl start kubelet (on worker2)"
  t "jp pod -n kube-system -l component=kube-apiserver -o jsonpath='{.items[0].spec.containers[0].command}' | grep -q audit-policy-file" "API audit logging enabled" "sudo ops/enable-audit.sh"
}

case "${1:-all}" in
  4.1) lab41;; 4.2) lab42;; 4.3) lab43;; 4.4) lab44;; 4.5) lab45;; 4.6) lab46;; 4.7) lab47;; 4.8) lab48;; 4.9) lab49;;
  all) lab41; lab42; lab43; lab44; lab45; lab46; lab47; lab48; lab49;;
  *) echo "usage: bin/check.sh 4.1 ... 4.9 | all"; exit 1;;
esac
echo; echo "passed $pass, failed $fail"
[ "$fail" -eq 0 ]
