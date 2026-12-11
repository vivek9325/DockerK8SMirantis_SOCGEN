#!/usr/bin/env bash
# Validate the Day 2 cluster. Run on cp1 as the user who owns ~/.kube/config.
#   k8s/validate.sh                                    (tests with nginx:1.27 on port 80)
#   IMAGE=docker.io/<your-id>/tripbook:1.1 PORT=8080 k8s/validate.sh   (tests with your own image)
# Creates the namespace "validate", tests scheduling, Services and DNS, then deletes it.
set -u
IMAGE="${IMAGE:-nginx:1.27}"; PORT="${PORT:-80}"; WANT_NODES="${WANT_NODES:-3}"
pass=0; fail=0
ok()  { printf '  PASS  %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '  FAIL  %s\n' "$1"; [ -n "${2:-}" ] && printf '        hint: %s\n' "$2"; fail=$((fail+1)); }

echo "Cluster"
n=$(kubectl get nodes --no-headers 2>/dev/null | wc -l)
r=$(kubectl get nodes --no-headers 2>/dev/null | awk '$2=="Ready"' | wc -l)
[ "$n" -ge "$WANT_NODES" ] && ok "$n nodes registered" || bad "$n of $WANT_NODES nodes registered" "kubeadm join on the missing workers (Lab 2.6)"
[ "$r" -eq "$n" ] && [ "$n" -gt 0 ] && ok "all $n nodes Ready" || bad "$r of $n nodes Ready" "kubectl describe node <name>; is Calico running there?"
v=$(kubectl get nodes -o jsonpath='{range .items[*]}{.status.nodeInfo.kubeletVersion}{"\n"}{end}' | sort -u | wc -l)
[ "$v" -eq 1 ] && ok "one kubelet version: $(kubectl get nodes -o jsonpath='{.items[0].status.nodeInfo.kubeletVersion}')" || bad "nodes run $v different kubelet versions"
kubectl get --raw='/readyz' >/dev/null 2>&1 && ok "API server /readyz passes" || bad "API server /readyz fails" "kubectl get --raw='/readyz?verbose'"
np=$(kubectl get pods -A --no-headers 2>/dev/null | awk '$4!="Running" && $4!="Completed"' | wc -l)
[ "$np" -eq 0 ] && ok "every system Pod Running" || bad "$np Pods not Running" "kubectl get pods -A | grep -v Running"
if kubectl get tigerastatus >/dev/null 2>&1; then
  nf=$(kubectl get tigerastatus --no-headers | awk '$2!="True"' | wc -l)
  [ "$nf" -eq 0 ] && ok "Calico components AVAILABLE" || bad "$nf Calico components not available" "kubectl get tigerastatus"
else bad "Calico not installed" "Lab 2.5 step 6"; fi

echo "Workload test with $IMAGE"
kubectl create namespace validate >/dev/null 2>&1
kubectl -n validate create deployment web --image="$IMAGE" --replicas=2 --port="$PORT" >/dev/null
kubectl -n validate patch deployment web --type=json -p='[{"op":"add","path":"/spec/template/spec/topologySpreadConstraints","value":[{"maxSkew":1,"topologyKey":"kubernetes.io/hostname","whenUnsatisfiable":"DoNotSchedule","labelSelector":{"matchLabels":{"app":"web"}}}]}]' >/dev/null
if kubectl -n validate rollout status deployment/web --timeout=180s >/dev/null 2>&1; then
  ok "Deployment web rolled out"
  nodes=$(kubectl -n validate get pods -l app=web -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | sort -u | tr '\n' ' ')
  [ "$(echo $nodes | wc -w)" -ge 2 ] && ok "replicas on different nodes: $nodes" || bad "replicas all on: $nodes"
else bad "Deployment web did not become ready" "kubectl -n validate describe pods"; fi
kubectl -n validate expose deployment web --port=80 --target-port="$PORT" >/dev/null
ip=$(kubectl -n validate get svc web -o jsonpath='{.spec.clusterIP}')
out=$(kubectl -n validate run probe --image=busybox:1.36 --restart=Never --rm -i --quiet --command -- \
  sh -c "nslookup web.validate.svc.cluster.local >/tmp/ns 2>&1 && grep -c '$ip' /tmp/ns; wget -qO- -T 5 http://web >/dev/null && echo HTTP_OK" 2>/dev/null)
echo "$out" | grep -q '^[1-9]' && ok "DNS: web.validate.svc.cluster.local -> $ip" || bad "DNS lookup of the Service failed" "kubectl -n kube-system get pods -l k8s-app=kube-dns"
echo "$out" | grep -q HTTP_OK && ok "HTTP through the Service answered" || bad "HTTP through the Service failed" "kubectl -n validate get endpointslices"
kubectl delete namespace validate --wait=false >/dev/null 2>&1

echo; echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
