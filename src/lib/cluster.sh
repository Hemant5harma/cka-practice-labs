k() { kubectl --context "$ctx" "$@"; }
h() { helm --kube-context "$ctx" "$@"; }
jp() { local fmt=$1; shift; k get "$@" -o "jsonpath=$fmt"; }
gt() { local fmt=$1; shift; k get "$@" -o "go-template=$fmt"; }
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
  if [[ -n $want ]]; then expect "$desired" "$want" 'Desired replicas'; fi
  [[ "$generation" == "$observed" && "$desired" =~ ^[1-9][0-9]*$ && "$total" == "$desired" && "$updated" == "$desired" && "$current" == "$desired" && "$available" == "$desired" ]] ||
    pending "$ns/$dep not fully rolled out. Ready ${current:-0} of ${desired:-0}. Inspect kubectl -n $ns describe deploy $dep."
  ok "$ns/$dep has $desired updated, ready replicas"
}
field() {
  local expected=$1 path=$2 actual
  shift 2
  actual=$(jp "$path" "$@")
  expect "$actual" "$expected"
}
rollout() { k -n "$1" rollout status "deploy/$2" --timeout=300s; }
restore_deployment() {
  local dep=$1
  k -n "$home" delete deploy "$dep" --ignore-not-found
  start | awk -v dep="$dep" '
    function flush() {
      if ((doc ~ /kind: Deployment\n/ && index(doc,"  name: "dep"\n")) || doc ~ /kind: ConfigMap\n/)
        print "---\n" doc
      doc=""
    }
    /^---/{flush();next} {doc=doc $0"\n"} END{flush()}' | k create -f -
}
