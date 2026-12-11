#!/usr/bin/env bash
# Lab 5.6: start the troubleshooting scenarios. Symptoms only; the fixes are yours to find.
#   bin/break.sh list | 1 ... 4 | all | node | reset
set -u
cd "$(dirname "$0")/.." || exit 1
names=(x "promo: a new site that never answers" "deals: a route that answers 500" "partners: an HTTPS Gateway that never comes up" "reports: a service that keeps restarting")
files=(x t1-promo t2-deals t3-partners t4-reports)
start() { kubectl apply -f "trouble/${files[$1]}.yaml" >/dev/null && echo "Scenario $1 started: ${names[$1]}"; }
case "${1:-list}" in
  list) for i in 1 2 3 4; do echo "  $i  ${names[$i]}"; done
        echo "  node  a worker node goes quiet (instructions)" ;;
  [1-4]) start "$1" ;;
  all) for i in 1 2 3 4; do start "$i"; done ;;
  node) cat <<'TXT'
Node scenario (do this yourself, on mke3):
  sudo systemctl stop k0sworker
Then, from the workstation, find out what is wrong with mke3, using kubectl,
the support dump, and the node itself. Put it right on mke3 when you are done.
TXT
  ;;
  reset)
    kubectl delete -f trouble/t2-deals.yaml -f trouble/t3-partners.yaml -f trouble/t4-reports.yaml --ignore-not-found
    kubectl delete namespace promo --ignore-not-found
    kubectl -n tripbook-gw delete secret partners-tls --ignore-not-found ;;
  *) echo "usage: bin/break.sh list | 1..4 | all | node | reset"; exit 1 ;;
esac
