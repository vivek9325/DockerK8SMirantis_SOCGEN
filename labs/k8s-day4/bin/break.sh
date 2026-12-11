#!/usr/bin/env bash
# Lab 4.9: start the troubleshooting scenarios. Symptoms only; the fixes are yours to find.
#   bin/break.sh list | 1 ... 7 | all | node | reset
set -u
cd "$(dirname "$0")/.." || exit 1
names=(x "brochure (trouble)" "pricing (trouble)" "reports (trouble)" "inventory (trouble)" "checkout (trouble)" "search (trouble)" "ledger (trouble-quota)")
files=(x t1-image t2-crash t3-pending t4-service t5-init t6-probe t7-quota)
start() { kubectl apply -f trouble/00-namespaces.yaml >/dev/null && kubectl apply -f "trouble/${files[$1]}.yaml" && echo "Scenario $1 started: ${names[$1]}"; }
case "${1:-list}" in
  list) for i in 1 2 3 4 5 6 7; do echo "  $i  ${names[$i]}"; done
        echo "  node  instructions for the node scenario (worker2)" ;;
  [1-7]) start "$1" ;;
  all) for i in 1 2 3 4 5 6 7; do start "$i"; done ;;
  node) cat <<'TXT'
Node scenario (do this yourself, on worker2):
  sudo systemctl stop kubelet
Then, from cp1, find out what is wrong with worker2 and what still runs on it.
Put it right on worker2 when you are done.
TXT
  ;;
  reset) kubectl delete namespace trouble trouble-quota --ignore-not-found ;;
  *) echo "usage: bin/break.sh list | 1..7 | all | node | reset"; exit 1 ;;
esac
