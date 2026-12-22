#!/usr/bin/env bash
# Harbor 15. This script never changes your current kubeconfig context.
set -Eeuo pipefail
cd "$(dirname "$0")"
umask 077
export LC_ALL=C
# Do not let Git Bash rewrite in-container paths, URLs or JSON patches.
case "$OSTYPE" in msys*|cygwin*) export MSYS2_ARG_CONV_EXCL='*' ;; esac
usage() {
  echo 'Usage: bash lab.sh {show|setup|solve|check|cutover} QUESTION'
  echo 'Example: bash setup.sh 1    then    bash answer.sh 1'
}
case ${1:-} in -h|--help|'') usage; exit 0;; esac
[[ $# == 2 && $2 =~ ^(0?[1-9]|1[0-5])$ ]] || { usage >&2; exit 2; }
action=$1
n=$((10#$2))
printf -v dir 'q%02d' "$n"
if (( n >= 10 )); then dir="lab$n"; fi
case "$action" in
  show) cat "$dir/README.md"; exit;;
  setup|solve|check) ;;
  cutover) [[ $n == 12 ]] || { usage >&2; exit 2; };;
  *) usage >&2; exit 2;;
esac
source lib/common.sh
source lib/setup.sh
source lib/solve.sh
source lib/checks.sh
source lib/check.sh
source lib/node.sh

tmp=$(mktemp -d .harbor.XXXXXXXX)
pf=''
rule_owned=0
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'echo "NOT PASSED ($dir). Check the reported command or prerequisites above." >&2' ERR
if [[ $n == 3 ]]; then
  node_guard
else
  need kubectl
  cluster=harbor15
  if [[ $n == 6 || $n == 13 ]]; then cluster=harbor-net; fi
  ctx="kind-$cluster"
  actual=$(kubectl config current-context)
  [[ "$actual" == "$ctx" ]] || die "Expected $ctx, found $actual. Select the dedicated kubeconfig."
  k get node "$cluster-control-plane" -o name >/dev/null
fi
case "$action" in
  setup)
    setup_question
    echo "SETUP $dir complete. Read $dir/README.md. Allow workloads time to start."
    ;;
  solve)
    solve_question
    echo "Reference changes submitted. Check after reconciliation with bash answer.sh $n."
    ;;
  check)
    "check_$n"
    printf 'PASS Q%02d - all automated checks succeeded\n' "$n"
    ;;
  cutover)
    check_12 before
    k -n quay delete ingress dock
    check_12
    echo 'PASS Q12 - before and after cutover'
    ;;
esac

