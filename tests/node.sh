#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./q3
tmp=$(mktemp -d .harbor.XXXXXXXX)
trap cleanup EXIT
dir=$tmp
dpkg-query() { printf 'install ok installed %s\n' "$version"; }
systemctl() { if [[ $1 == is-enabled ]]; then echo "$enabled"; else echo "$active"; fi; }
sysctl() { if [[ $2 == *max ]]; then echo "$max"; else echo 1; fi; }
for variant in valid epoch disabled inactive wrong-live missing-file-value override wrong-package; do
  max=131072
  enabled=enabled
  active=active
  version='0.4.3~3-0~ubuntu-jammy'
  cp src/q03/settings.conf "$dir/settings"
  case "$variant" in
    epoch) version=0:$version;;
    disabled) enabled=disabled;;
    inactive) active=inactive;;
    wrong-live) max=196608;;
    missing-file-value) : > "$dir/settings";;
    override) echo 'net.ipv4.ip_forward = 0' >> "$dir/settings";;
    wrong-package) version=unknown;;
  esac
  status=0
  (report "$dir/settings") >"$dir/output" 2>&1 || status=$?
  if [[ $variant == valid || $variant == epoch ]]; then
    [[ $status == 0 ]] && grep -q '11/11' "$dir/output" || { cat "$dir/output"; exit 1; }
  else
    [[ $status == 1 ]] && grep -q '\[FAIL\]' "$dir/output" || { cat "$dir/output"; exit 1; }
  fi
  echo "PASS simulated Q3 case $variant"
done
