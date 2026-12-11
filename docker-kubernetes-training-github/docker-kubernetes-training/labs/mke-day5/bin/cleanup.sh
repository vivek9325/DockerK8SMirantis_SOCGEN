#!/usr/bin/env bash
# Remove the Day 5 lab workloads. The MKE cluster itself stays; to remove it, see the Lab Guide appendix.
set -u
cd "$(dirname "$0")/.." || exit 1
kubectl delete namespace promo tripbook tripbook-gw team-dev team-qa --ignore-not-found
echo "Orgs, teams, users and grants live in MKE: delete them in the Dashboard (Access Control)."
echo "Support dumps and bundles in your home folder contain cluster details: delete them when the case is closed."
