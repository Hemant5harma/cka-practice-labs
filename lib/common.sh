# Shared functions. Every command targets the validated context.
die() { printf 'NOT PASSED (%s) %s\n' "$dir" "$*" >&2; exit 1; }
ok() { printf '  OK   %s\n' "$*"; }
need() { command -v "$1" >/dev/null || die "Missing command $1 for this exercise."; }
k() { kubectl --context "$ctx" "$@"; }
h() { helm --kube-context "$ctx" "$@"; }
jp() { local fmt=$1; shift; k get "$@" -o "jsonpath=$fmt"; }
gt() { local fmt=$1; shift; k get "$@" -o "go-template=$fmt"; }
expect() {
  [[ "$1" == "$2" ]] || die "$3 (expected '$2', got '$1')"
  ok "$3"
}
# An API error must not be mistaken for an absent object.
absent() {
  local found
  found=$(k get "$@" --ignore-not-found -o name)
  [[ -z "$found" ]] || die "Already present: $found. Resume the exercise or use a fresh lab."
}
ready() {
  local ns=$1 dep=$2 want=${3:-} row generation observed desired total updated current available
  row=$(jp '{.metadata.generation}{"|"}{.status.observedGeneration}{"|"}{.spec.replicas}{"|"}{.status.replicas}{"|"}{.status.updatedReplicas}{"|"}{.status.readyReplicas}{"|"}{.status.availableReplicas}' -n "$ns" deploy "$dep")
  IFS='|' read -r generation observed desired total updated current available <<< "$row"
  [[ "$generation" == "$observed" && "$desired" =~ ^[1-9][0-9]*$ && "$total" == "$desired" && "$updated" == "$desired" && "$current" == "$desired" && "$available" == "$desired" && ( -z "$want" || "$desired" == "$want" ) ]] ||
    die "$ns/$dep not fully rolled out. Ready ${current:-0} of ${desired:-0}. Inspect kubectl -n $ns describe deploy $dep."
  ok "$ns/$dep has $desired updated, ready replicas"
}
stop_forward() {
  local winpid
  if [[ -n "$pf" ]]; then
    # Git Bash can put a native kubectl.exe below a waiting MSYS process.
    # Only target the process tree of our own, still-running background job.
    if [[ $OSTYPE == msys* ]] && kill -0 "$pf" 2>/dev/null; then
      winpid=$(ps -p "$pf" | awk -v job="$pf" 'NR==1 {for(i=1;i<=NF;i++) if($i=="WINPID") col=i} NR==2 && $1==job && col {print $col}') || winpid=
      if [[ $winpid =~ ^[1-9][0-9]*$ ]] && kill -0 "$pf" 2>/dev/null; then
        taskkill.exe /PID "$winpid" /T /F >/dev/null 2>&1 || :
      fi
    fi
    kill "$pf" 2>/dev/null || :
    wait "$pf" 2>/dev/null || :
    pf=''
  fi
}
cleanup() {
  local rc=$?
  trap - ERR EXIT
  set +e
  stop_forward
  if [[ "$rule_owned" == 1 ]]; then
    k -n channel delete networkpolicy close-pier --ignore-not-found || rc=1
  fi
  if [[ "$tmp" == .harbor.???????? && -d "$tmp" ]]; then
    rm -f -- "$tmp"/*
    rmdir "$tmp"
  fi
  exit "$rc"
}
forward() {
  local ns=$1 svc=$2 port=$3 i
  stop_forward
  : > "$tmp/forward"
  kubectl --context "$ctx" -n "$ns" port-forward --address 127.0.0.1 "svc/$svc" ":$port" >"$tmp/forward" 2>&1 &
  pf=$!
  for ((i=0;i<120;i++)); do
    if [[ $(<"$tmp/forward") =~ 127\.0\.0\.1:([0-9]+)[[:space:]]+[-] ]]; then
      local_port=${BASH_REMATCH[1]}
      return 0
    fi
    kill -0 "$pf" 2>/dev/null || break
    sleep 0.2
  done
  cat "$tmp/forward" >&2
  die "Cannot forward $ns/$svc. Check its ready endpoints."
}
cert() {
  gt '{{index .data "tls.crt" | base64decode}}' -n "$1" secret "$1-tls" > "$tmp/lab.crt"
  [[ -s "$tmp/lab.crt" ]] || die 'Missing lab certificate'
}
http_probe() {
  local url=$1 marker=$2 status
  shift 2
  status=$(curl -q --noproxy '*' --max-time 10 -sS -o "$tmp/body" -w '%{http_code}' "$@" "$url")
  expect "$status" 200 "HTTP 200 on $url"
  grep -Fq "$marker" "$tmp/body" || die "Expected response containing $marker"
  ok "Backend response contains $marker"
}
pod_ip() {
  local ip
  ip=$(jp '{.items[0].status.podIP}' -n "$1" pods -l "app=$2")
  [[ -n "$ip" ]] || die "No Pod IP for $1/$2"
  printf '%s' "$ip"
}
probe() {
  local ns=$1 name=$2 url=$3 marker=$4 mode=${5:-allow} response
  if response=$(k -n "$ns" exec "deploy/$name" -- wget -T 3 -qO- "$url" 2>&1); then
    [[ $mode == allow ]] || die "Unexpected access from $ns/$name"
    [[ $response == *"$marker"* ]] || die "Wrong response for $ns/$name"
    ok "$ns/$name reached the expected backend"
  elif [[ $mode == deny && "$response" == *wget:* && "$response" =~ (timed[[:space:]]out|timeout) ]]; then
    ok "$ns/$name blocked by timeout"
  else
    die "Probe from $ns/$name failed: $response"
  fi
}
stock_traffic() {
  local ip
  ip=$(pod_ip vault stock)
  probe fleet scanner "http://$ip:8080/" harbor-stock
  probe fleet guest "http://$ip:8080/" harbor-stock "$1"
  probe visitor scanner "http://$ip:8080/" harbor-stock "$1"
}
highest_priority() {
  jp '{range .items[*]}{.metadata.name}{" "}{.value}{"\n"}{end}' priorityclass |
    awk '$1 !~ /^system-/ && $1!="harbor-expedite" {if (!seen || $2>m) m=$2; seen=1} END {print seen ? m : 0}'
}
export_table() {
  k get crd | awk 'NR==1 || $1 ~ /^[^.]+\.(acme\.)?cert-manager\.io$/'
}

