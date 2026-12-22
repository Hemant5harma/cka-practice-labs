#!/usr/bin/env bash
# Verify the host-grading logic against fake command output. No sudo, no kernel changes.
set -euo pipefail
cd "$(dirname "$0")"
source lib/common.sh
source lib/node.sh
dir=$(mktemp -d .node-test.XXXXXXXX)
trap 'rm -f "$dir/boot-before.txt" "$dir/settings" "$dir/result"; rmdir "$dir"' EXIT
echo before > "$dir/boot-before.txt"
dpkg-query() { printf '%s\n' 'Status: install ok installed' 'Version: 0.4.3~3-0~ubuntu-jammy'; }
systemctl() {
  if [[ $1 == is-enabled ]]; then echo "$enabled"; else echo active; fi
}
sysctl() {
  if [[ $2 == *max ]]; then echo "$max"; else echo 1; fi
}
for variant in valid no-reboot disabled wrong-live missing-file-value; do
  boot=after
  max=196608
  enabled=enabled
  cp q03/harbor.conf "$dir/settings"
  case "$variant" in
    no-reboot) boot=before;;
    disabled) enabled=disabled;;
    wrong-live) max=131072;;
    missing-file-value) : > "$dir/settings";;
  esac
  if (grade_node "$boot" "$dir/settings") >"$dir/result" 2>&1; then
    [[ "$variant" == valid ]] || die "Invalid fixture passed: $variant"
  else
    [[ "$variant" != valid ]] || { cat "$dir/result"; exit 1; }
  fi
  echo "PASS simulated Q03 case $variant"
done

