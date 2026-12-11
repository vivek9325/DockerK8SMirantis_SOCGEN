#!/usr/bin/env bash
# Removes everything the Day 1 labs created: containers, images and ~/lab files.
# Leaves Docker Engine, /etc/docker/daemon.json and the base images ubuntu:24.04 and busybox:1.36.
set -u
echo "Removing lab containers"
for c in lab-web lab-limited lab-oom web web11 flat flaky always ns-demo p-local p-all; do
  docker container inspect "$c" >/dev/null 2>&1 && docker rm -f "$c" >/dev/null && echo "  $c"; done
echo "Removing lab images"
for i in tripbook:1.0 tripbook:1.1 tripbook:latest tripbook:1.0-patched tripbook:flat \
         registry.example.com/travel/tripbook:1.0 \
         demo:shell demo:exec demo:entry demo:copyadd demo:layers-bad demo:layers-good; do
  docker image inspect "$i" >/dev/null 2>&1 && docker rmi "$i" >/dev/null && echo "  $i"; done
rm -f "$HOME/lab/tripbook-1.0.tar" "$HOME/lab/web-fs.tar" && echo "Removed ~/lab/*.tar"
docker builder prune -f >/dev/null 2>&1 && echo "Cleared the build cache"
docker system df
