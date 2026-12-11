#!/usr/bin/env bash
# Day 3 lab checker. Run on cp1 as the kubectl user. Read-only.
#   bin/check.sh 3.1 | 3.2 | 3.3 | 3.4 | 3.5 | 3.6 | all
set -u
cd "$(dirname "$0")/.." || exit 1
pass=0; fail=0
ok()  { printf '  \033[32mPASS\033[0m  %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '  \033[31mFAIL\033[0m  %s\n' "$1"; [ -n "${2:-}" ] && printf '        hint: %s\n' "$2"; fail=$((fail+1)); }
t()   { if eval "$1" >/dev/null 2>&1; then ok "$2"; else bad "$2" "${3:-}"; fi; }
jp()  { kubectl get "$@" 2>/dev/null; }
avail() { a=$(jp deploy "$1" ${2:+-n "$2"} -o jsonpath='{.status.availableReplicas}'); w=$(jp deploy "$1" ${2:+-n "$2"} -o jsonpath='{.spec.replicas}'); [ -n "$a" ] && [ "$a" = "$w" ]; }
lbip() { jp svc "$1" ${2:+-n $2} -o jsonpath='{.status.loadBalancer.ingress[0].ip}'; }

lab31() {
  echo "Lab 3.1  Pods and kubectl"
  t "! grep -q 'docker.io/YOUR_ID/' k8s/*.yaml" "manifests use your Docker ID" "bin/set-id.sh <your-id>"
  t "[ \"\$(jp pod tripbook -o jsonpath='{.status.phase}')\" = Running ]" "Pod tripbook Running" "kubectl apply -f k8s/01-pod.yaml"
  t "[ \"\$(jp pod tripbook -o jsonpath='{.metadata.labels.tier}')\" = web ]" "Pod tripbook labelled tier=web"
  t "[ -n \"\$(jp pod tripbook -o jsonpath='{.metadata.annotations.tripbook\.example\.com/owner}')\" ]" "Pod tripbook has an owner annotation" "kubectl annotate (Lab 3.1 step 7)"
  t "[ \"\$(jp pod multi -o jsonpath='{.status.initContainerStatuses[?(@.name==\"prepare\")].state.terminated.reason}')\" = Completed ]" "init container prepare completed" "kubectl apply -f k8s/02-pod-multi.yaml"
  t "[ \"\$(jp pod multi -o jsonpath='{.status.initContainerStatuses[?(@.name==\"log-shipper\")].started}')\" = true ]" "sidecar log-shipper running" "kubectl logs multi -c log-shipper"
  t "kubectl logs multi -c log-shipper --tail=50 | grep -q 'app wrote line'" "sidecar ships the app's lines"
  t "jp pods -A -o jsonpath='{range .items[*]}{.metadata.name}{\"\\n\"}{end}' | grep -q '^static-clock-'" "static Pod static-clock has a mirror Pod" "copy k8s/03-static-pod.yaml to /etc/kubernetes/manifests on worker1"
}

lab32() {
  echo "Lab 3.2  Services"
  t "avail web" "Deployment web available" "kubectl apply -f k8s/04-web.yaml"
  t "[ \"\$(jp endpointslices -l kubernetes.io/service-name=web -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{\"\\n\"}{end}' | grep -c .)\" -ge 3 ]" "Service web has 3 endpoints"
  t "[ \"\$(jp svc web-nodeport -o jsonpath='{.spec.ports[0].nodePort}')\" = 30080 ]" "web-nodeport on node port 30080"
  t "[ \"\$(jp svc web-headless -o jsonpath='{.spec.clusterIP}')\" = None ]" "web-headless is headless"
  t "jp deploy controller -n metallb-system -o name" "MetalLB installed" "Lab 3.2 step 6"
  t "[ -n \"\$(lbip web-lb)\" ]" "web-lb has an external IP ($(lbip web-lb))" "kubectl apply -f k8s/05-metallb-pool.yaml"
  t "curl -fs -m 5 http://\$(lbip web-lb)/health" "web-lb answers on its external IP"
}

lab33() {
  echo "Lab 3.3  Ingress"
  t "avail traefik traefik" "Traefik running in namespace traefik" "Lab 3.3 step 2"
  t "jp ingressclass traefik -o name" "IngressClass traefik exists"
  ip=$(lbip traefik traefik)
  t "[ -n \"$ip\" ]" "Traefik has an external IP (${ip:-none})" "is MetalLB's pool configured?"
  t "avail classic" "Deployment classic available" "kubectl apply -f k8s/06-ingress.yaml"
  t "curl -fs -m 5 -H 'Host: tripbook.example.com' http://$ip/version | grep -q '\"mode\": \"web\"'" "tripbook.example.com routes to web"
  t "curl -fs -m 5 -H 'Host: classic.tripbook.example.com' http://$ip/ | grep -q 'Welcome to tripbook'" "classic.tripbook.example.com routes to classic"
}

lab34() {
  echo "Lab 3.4  Deployments, DaemonSets, Jobs"
  t "avail shop-web" "Deployment shop-web available" "kubectl apply -f k8s/07-rollout.yaml"
  img=$(jp deploy shop-web -o jsonpath='{.spec.template.spec.containers[0].image}')
  t "echo '$img' | grep -q ':2.1\$'" "shop-web runs 2.1 after the rollback ($img)" "Lab 3.4 steps 4 to 6"
  t "[ \"\$(jp deploy shop-web -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}')\" -ge 4 ]" "shop-web has gone through at least 4 revisions"
  n=$(kubectl get nodes --no-headers | wc -l)
  t "[ \"\$(jp ds node-agent -o jsonpath='{.status.numberReady}')\" = $n ]" "DaemonSet node-agent ready on all $n nodes" "kubectl apply -f k8s/08-daemonset.yaml"
  t "[ \"\$(jp job price-check -o jsonpath='{.status.succeeded}')\" = 4 ]" "Job price-check: 4 completions" "kubectl apply -f k8s/09-jobs.yaml"
  t "[ \"\$(jp jobs -o jsonpath='{range .items[*]}{.metadata.ownerReferences[0].name}{\"\\n\"}{end}' | grep -c nightly-report)\" -ge 1 ]" "CronJob nightly-report has created a Job" "wait 2 minutes, or kubectl create job --from=cronjob/nightly-report"
}

lab35() {
  echo "Lab 3.5  Multi-tier application"
  for d in redis api web; do t "avail $d shop" "shop/$d available" "kubectl -n shop get pods"; done
  t "[ \"\$(jp svc redis -n shop -o jsonpath='{.spec.type}')\" = ClusterIP ]" "Redis reachable only inside the cluster"
  ip=$(lbip traefik traefik)
  t "curl -fs -m 5 -H 'Host: shop.tripbook.example.com' http://$ip/ | grep -q 'booked'" "shop.tripbook.example.com serves the page" "kubectl -n shop describe ingress shop"
  t "curl -fs -m 5 -X POST -H 'Host: shop.tripbook.example.com' 'http://$ip/book?id=1002' | grep -q '\"bookings\"'" "a booking goes through web, api and Redis"
}

lab36() {
  echo "Lab 3.6  Health probes"
  t "avail probes" "Deployment probes available" "kubectl apply -f k8s/11-probes.yaml"
  for p in startupProbe livenessProbe readinessProbe; do
    t "[ -n \"\$(jp deploy probes -o jsonpath=\"{.spec.template.spec.containers[0].$p.periodSeconds}\")\" ]" "probes has a $p"; done
  t "[ \"\$(jp pods -l app=probes -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount}{\"\\n\"}{end}' | sort -n | tail -1)\" -ge 1 ]" "a liveness failure restarted a container" "Lab 3.6 step 4"
}

case "${1:-}" in
  3.1) lab31;; 3.2) lab32;; 3.3) lab33;; 3.4) lab34;; 3.5) lab35;; 3.6) lab36;;
  all) lab31; lab32; lab33; lab34; lab35; lab36;;
  *) echo "usage: $0 3.1|3.2|3.3|3.4|3.5|3.6|all"; exit 2;;
esac
echo; echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
