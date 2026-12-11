#!/usr/bin/env bash
# Docker Day 1 lab checker. Usage: bin/check.sh [1.1|1.2|1.3|1.4|1.5|all]
# Read-only: it inspects Docker and files, and changes nothing.
set -u
pass=0; fail=0
ok()  { printf '  \033[32mPASS\033[0m  %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '  \033[31mFAIL\033[0m  %s\n' "$1"; [ -n "${2:-}" ] && printf '        hint: %s\n' "$2"; fail=$((fail+1)); }
fmt() { docker inspect --format "$2" "$1" 2>/dev/null; }

lab11() {
  echo "Lab 1.1  Install and configure Docker Engine"
  command -v docker >/dev/null && ok "docker CLI installed" || { bad "docker CLI installed" "sudo apt-get install docker-ce docker-ce-cli"; return; }
  if docker info >/dev/null 2>&1; then ok "daemon reachable without sudo"
  else bad "daemon reachable without sudo" "sudo usermod -aG docker \$USER, then log out and in (or newgrp docker)"; return; fi
  v=$(docker version --format '{{.Server.Version}}'); [ "${v%%.*}" -ge 29 ] 2>/dev/null \
    && ok "Docker Engine $v (29 or later)" || bad "Docker Engine $v (29 or later)" "install docker-ce from download.docker.com"
  for p in docker-buildx-plugin docker-compose-plugin containerd.io; do
    dpkg -s "$p" >/dev/null 2>&1 && ok "package $p" || bad "package $p" "sudo apt-get install $p"; done
  f=/etc/docker/daemon.json
  if [ -r "$f" ] && python3 -c "import json,sys; c=json.load(open('$f')); sys.exit(0 if c.get('log-opts',{}).get('max-size') else 1)" 2>/dev/null
  then ok "$f sets log-opts.max-size"; else bad "$f sets log-opts.max-size" "see Lab 1.1 step 5"; fi
  docker info --format '{{.LiveRestoreEnabled}}' | grep -q true && ok "live-restore enabled" || bad "live-restore enabled" "add \"live-restore\": true and restart docker"
}

lab12() {
  echo "Lab 1.2  Container lifecycle"
  docker image inspect tripbook:1.0 >/dev/null 2>&1 && ok "image tripbook:1.0 built" || bad "image tripbook:1.0 built" "Lab 1.2 step 1: docker build -t tripbook:1.0 ."
  [ "$(fmt lab-web '{{.State.Status}}')" = running ] && ok "container lab-web running" || { bad "container lab-web running" "Lab 1.2 step 10"; return; }
  [ "$(fmt lab-web '{{.HostConfig.Init}}')" = true ] && ok "lab-web started with --init" || bad "lab-web started with --init" "docker rm -f lab-web, then run it again with --init"
  curl -fs -m 3 http://localhost:8080/health >/dev/null && ok "http://localhost:8080/health answers" || bad "http://localhost:8080/health answers" "publish -p 8080:8080"
}

lab13() {
  echo "Lab 1.3  Metrics, limits, ports and restart policies"
  [ "$(fmt lab-limited '{{.State.Status}}')" = running ] && ok "container lab-limited running" || { bad "container lab-limited running" "Lab 1.3 step 1"; return; }
  [ "$(fmt lab-limited '{{.HostConfig.Memory}}')" = 268435456 ] && ok "memory limit 256 MiB" || bad "memory limit 256 MiB" "docker update --memory 256m --memory-swap 256m lab-limited"
  [ "$(fmt lab-limited '{{.HostConfig.NanoCpus}}')" = 500000000 ] && ok "CPU limit 0.5" || bad "CPU limit 0.5" "--cpus 0.5"
  [ "$(fmt lab-limited '{{.HostConfig.RestartPolicy.Name}}')" = unless-stopped ] && ok "restart policy unless-stopped" || bad "restart policy unless-stopped" "docker update --restart unless-stopped lab-limited"
  docker port lab-limited 8080/tcp 2>/dev/null | grep -q '^127.0.0.1:9000$' && ok "published on 127.0.0.1:9000 only" || bad "published on 127.0.0.1:9000 only" "-p 127.0.0.1:9000:8080"
}

lab14() {
  echo "Lab 1.4  Images"
  for i in ubuntu:24.04 busybox:1.36; do
    docker image inspect "$i" >/dev/null 2>&1 && ok "image $i present" || bad "image $i present" "docker pull $i"; done
  a=$(fmt tripbook:1.0 '{{.Id}}'); b=$(fmt registry.example.com/travel/tripbook:1.0 '{{.Id}}')
  [ -n "$a" ] && [ "$a" = "$b" ] && ok "registry.example.com/travel/tripbook:1.0 tags the same image" || bad "registry.example.com/travel/tripbook:1.0 tags the same image" "docker tag tripbook:1.0 registry.example.com/travel/tripbook:1.0"
  [ -s "$HOME/lab/tripbook-1.0.tar" ] && tar -tf "$HOME/lab/tripbook-1.0.tar" 2>/dev/null | grep -q '^index.json$' \
    && ok "~/lab/tripbook-1.0.tar is an image archive" || bad "~/lab/tripbook-1.0.tar is an image archive" "docker save -o ~/lab/tripbook-1.0.tar tripbook:1.0"
}

lab15() {
  echo "Lab 1.5  Dockerfiles"
  for i in demo:shell demo:exec demo:entry demo:copyadd demo:layers-bad demo:layers-good; do
    docker image inspect "$i" >/dev/null 2>&1 && ok "image $i built" || bad "image $i built" "Lab 1.5 parts A to C"; done
  [ "$(fmt tripbook:1.1 '{{.Config.StopSignal}}')" = SIGINT ] && ok "tripbook:1.1 has STOPSIGNAL SIGINT" || bad "tripbook:1.1 has STOPSIGNAL SIGINT" "Lab 1.5 part D"
  [ -n "$(fmt tripbook:1.1 '{{if .Config.Healthcheck}}{{.Config.Healthcheck.Test}}{{end}}')" ] && ok "tripbook:1.1 has a HEALTHCHECK" || bad "tripbook:1.1 has a HEALTHCHECK" "Lab 1.5 part D"
  [ "$(fmt tripbook:1.1 '{{.Config.User}}')" = ubuntu ] && ok "tripbook:1.1 runs as ubuntu, not root" || bad "tripbook:1.1 runs as ubuntu, not root" "USER ubuntu"
  docker image inspect tripbook:1.0-patched >/dev/null 2>&1 && ok "tripbook:1.0-patched committed" || bad "tripbook:1.0-patched committed" "Lab 1.5 part E"
  [ -n "$(fmt tripbook:flat '{{.Config.Cmd}}' | grep server.py)" ] && ok "tripbook:flat imported with a CMD" || bad "tripbook:flat imported with a CMD" "docker import -c 'CMD [...]'"
}

case "${1:-all}" in
  1.1) lab11 ;; 1.2) lab12 ;; 1.3) lab13 ;; 1.4) lab14 ;; 1.5) lab15 ;;
  all) lab11; lab12; lab13; lab14; lab15 ;;
  *) echo "usage: $0 [1.1|1.2|1.3|1.4|1.5|all]"; exit 2 ;;
esac
echo; echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
