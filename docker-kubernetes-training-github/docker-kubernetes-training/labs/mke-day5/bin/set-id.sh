#!/usr/bin/env bash
# Put your Docker Hub ID into the manifests:  bin/set-id.sh <your-docker-id>
set -eu
id="${1:?usage: bin/set-id.sh <your-docker-id>}"
cd "$(dirname "$0")/.."
sed -i "s#docker.io/YOUR_ID/#docker.io/${id}/#g" k8s/*.yaml trouble/*.yaml
grep -h 'docker.io/' k8s/*.yaml trouble/*.yaml | sed 's/^ *//' | sort | uniq -c
