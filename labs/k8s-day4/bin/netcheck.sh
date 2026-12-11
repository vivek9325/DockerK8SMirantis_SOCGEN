#!/usr/bin/env bash
# Lab 4.5: test the shop's network paths and print allowed / BLOCKED for each.
#   bin/netcheck.sh
set -u
lb=$(kubectl -n traefik get svc traefik -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null)
py='import urllib.request,sys; urllib.request.urlopen(sys.argv[1], timeout=3)'
probe() {   # probe "<label>" <command...>
  local label="$1"; shift
  if timeout 15 "$@" >/dev/null 2>&1; then r=allowed; else r=BLOCKED; fi
  printf '  %-36s %s\n' "$label" "$r"
}
echo "shop network paths:"
probe "traefik -> web (/health)"        curl -fs -m 5 -H 'Host: shop.tripbook.example.com' "http://${lb:-none}/health"
probe "web -> DNS (resolve api)"        kubectl -n shop exec deploy/web -c web -- python3 -c 'import socket; socket.gethostbyname("api")'
probe "web -> api:8081"                 kubectl -n shop exec deploy/web -c web -- python3 -c "$py" http://api:8081/health
probe "api -> redis (api /ready)"       kubectl -n shop exec deploy/api -c api -- python3 -c "$py" http://localhost:8081/ready
probe "api -> web"                      kubectl -n shop exec deploy/api -c api -- python3 -c "$py" http://web/health
probe "outside/intruder -> web"         kubectl -n outside exec intruder -- wget -qO- -T 3 http://web.shop/health
probe "shop/visitor -> api:8081"        kubectl -n shop exec visitor -- wget -qO- -T 3 http://api:8081/health
