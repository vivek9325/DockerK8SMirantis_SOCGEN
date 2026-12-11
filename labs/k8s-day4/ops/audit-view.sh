#!/usr/bin/env bash
# Lab 4.9: show recent audit events for one namespace in a short table.
#   sudo ops/audit-view.sh [namespace] [lines]      (defaults: day4, last 2000 lines)
set -euo pipefail
ns="${1:-day4}"; n="${2:-2000}"
log=/var/log/kubernetes/audit/audit.log
[ -r "$log" ] || { echo "cannot read $log (run with sudo, after ops/enable-audit.sh)"; exit 1; }
prog=$(cat <<'PY'
import json, sys
ns = sys.argv[1]
row = "{:<9} {:<15} {:<30} {:<7} {:<36} {}"
print(row.format("TIME", "LEVEL", "USER", "VERB", "RESOURCE/NAME", "CODE"))
for line in sys.stdin:
    try:
        e = json.loads(line)
    except ValueError:
        continue
    o = e.get("objectRef") or {}
    if o.get("namespace") != ns:
        continue
    what = o.get("resource", "") + ("/" + o["name"] if o.get("name") else "")
    code = (e.get("responseStatus") or {}).get("code", "")
    print(row.format(e.get("stageTimestamp", "")[11:19], e.get("level", ""),
                     e.get("user", {}).get("username", "")[:30], e.get("verb", ""), what[:36], code))
PY
)
tail -n "$n" "$log" | python3 -c "$prog" "$ns"
