#!/usr/bin/env bash
# Remove what Labs 2.1 to 2.3 created on the Docker VM. Keeps images, Docker Engine and daemon.json.
# Add --all to also delete the volumes (your registry's images and the tripdata backups).
set -u
echo "Removing lab containers"
for c in vol-web vol-web2 bind-web alpha beta api api2 api3 client hostnet registry; do
  docker container inspect "$c" >/dev/null 2>&1 && docker rm -f "$c" >/dev/null && echo "  $c"; done
echo "Removing lab networks"
for n in tripnet tripnet-fixed; do docker network inspect "$n" >/dev/null 2>&1 && docker network rm "$n" >/dev/null && echo "  $n"; done
if [ "${1:-}" = --all ]; then
  echo "Removing lab volumes"
  for v in tripdata tripdata-restored tripdata-copy registry-data; do
    docker volume inspect "$v" >/dev/null 2>&1 && docker volume rm "$v" >/dev/null && echo "  $v"; done
  rm -rf "$HOME/lab2" && echo "Removed ~/lab2"
else echo "Volumes kept (run with --all to delete them)"; fi
