umask 077
export LC_ALL=C
case "$OSTYPE" in msys*|cygwin*) export MSYS2_ARG_CONV_EXCL='*' ;; esac

die() { printf '%s\n' "$*" >&2; exit 1; }
ok() { printf '  OK  %s\n' "$*"; }
need() { command -v "$1" >/dev/null || die "Missing $1. $requires"; }
confirm() {
  local reply
  printf '%s [y/N] ' "$1"
  read -r reply && [[ $reply == [yY] || $reply == [yY][eE][sS] ]] || die 'Cancelled.'
}
supply() {
  local path=$1
  [[ ! -L $path ]] || die "Unexpected symbolic link at $path"
  cat > "$tmp/material"
  if [[ -e $path ]]; then
    cmp -s "$tmp/material" "$path" || die "Different file at $path. Use a new folder to keep your work."
  else
    (set -C; cat "$tmp/material" > "$path")
  fi
}
expect() {
  [[ $1 == "$2" ]] || die "${3:-Value} expected $2, found ${1:-<missing>}."
}
pending() { echo "$*"; exit 75; }

# Each independent criterion runs with errexit in its own shell. A failed
# command stops that criterion, including its dependent probes, but no others.
item() {
  local label=$1 status
  shift
  set +e
  (
    set -e
    trap 'exit 130' INT
    trap 'exit 143' TERM
    "$@"
  ) >"$tmp/result" 2>&1
  status=$?
  set -e
  total=$((total + 1))
  case $status in
    0) passed=$((passed + 1)); echo "[PASS] $label";;
    130|143) exit "$status";;
    75) waiting=$((waiting + 1)); echo "[WAIT] $label";;
    *) echo "[FAIL] $label";;
  esac
  if (( status != 0 )); then
    if [[ -s $tmp/result ]]; then sed 's/^/       /' "$tmp/result"
    else echo "       Check $label and retry."; fi
  fi
}
report() {
  local total=0 passed=0 waiting=0
  printf '\nQ%s  /  Evaluation\n' "$n"
  grade "$@"
  (( total > 0 )) || die 'No checks ran.'
  printf '\nScore  %d/%d (%d%%)\n' "$passed" "$total" "$(((passed * 100 + total / 2) / total))"
  if (( passed == total )); then
    if [[ ${1:-} == before ]]; then echo 'Ready for cutover.'; else echo "PASS Q$n"; fi
    return
  fi
  if (( passed + waiting == total )); then
    echo "PENDING  Wait for readiness, then run bash q$n check."
    exit 2
  fi
  echo "TRY AGAIN  Fix the failed items and run bash q$n check. For a clue, use bash q$n hint."
  exit 1
}
fresh_output() {
  [[ ! -e $1 && ! -L $1 ]] || die "Move the existing $1 to a safe place before starting a new attempt."
}
