#!/usr/bin/env bash
# Send N requests to www.tripbook.example.com/version and count the versions that answer.
#   bin/canary-count.sh [N] [extra curl args...]      e.g. bin/canary-count.sh 50 -H 'X-Canary: true'
set -euo pipefail
n="${1:-100}"; shift || true
eval "$("$(dirname "$0")/gw-ports.sh")"
for _ in $(seq 1 "$n"); do
  curl -s -m 3 "$@" --resolve "www.tripbook.example.com:${HTTP_PORT}:${NODE}" \
    "http://www.tripbook.example.com:${HTTP_PORT}/version" | grep -o '"version": *"[^"]*"' || echo '"version": "no answer"'
done | sort | uniq -c
