# Standalone dispatcher. Read-only options do not require a cluster.
umask 077
export LC_ALL=C
case "$OSTYPE" in msys*|cygwin*) export MSYS2_ARG_CONV_EXCL='*' ;; esac
help_text() {
  echo "CKA PRACTICE  /  Q$n    bash q$n OPTION"
  cat <<'HELP'
  --s   --setup       Prepare an isolated practice exercise
  --q   --question    Read the assignment
  --c   --check       Check live results
  --so  --solution    Print the worked solution and verification steps
  --r   --reset       Reset the exercise or show safe restart instructions
  --h   --help        List commands
HELP
  if [[ $n == 12 ]]; then echo '        --cutover     Test new route, retire dock, then retest'; fi
}
(( $# <= 1 )) || die "Use one option. Run bash q$n --h."
case ${1:---help} in
  --h|--help|-h|help) help_text; exit ;;
  --q|--question|show|question) question; exit ;;
  --so|--solution|solution) solution; exit ;;
  --s|--setup|setup) action=setup ;;
  --c|--check|check) action=check ;;
  --r|--reset|reset) action=reset ;;
  --cutover) [[ $n == 12 ]] || die 'Only Q12 supports --cutover'; action=cutover ;;
  *) die "Unknown option. Run bash q$n --h." ;;
esac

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
confirm() {
  local reply
  printf '%s [y/N] ' "$1"
  read -r reply && [[ $reply == [yY] || $reply == [yY][eE][sS] ]] || die 'Cancelled.'
}
case $n in
  2) home=radar;; 4) home=press;; 5) home=ledger;; 6) home=channel;; 7) home=kube-system;;
  8) home=lobby;; 9) home=dispatch;; 10) home=bridge;; 11) home=archive;; 12) home=quay;;
  13) home=vault;; 14) home=cert-manager;; 15) home=customs;;
esac
if [[ $action == reset ]]; then
  case $n in
    3) echo 'Restore your disposable VM snapshot and use a fresh folder. Host changes were left intact.'; exit ;;
    6) echo 'Recreate the isolated CNI-free cluster in a fresh workspace. Never remove a live CNI.'; exit ;;
    11) echo 'Use a fresh disposable node and folder. The retained database and claim were left intact.'; exit ;;
  esac
fi
[[ ! -L $dir ]] || die "Unexpected symbolic link at $dir"
tmp=$(mktemp -d .harbor.XXXXXXXX)
pf=''
rule_owned=0
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'if (( BASH_SUBSHELL == 0 )); then echo "NOT PASSED (Q$n). Inspect the error above and run bash q$n --q." >&2; fi' ERR
if [[ $n == 3 ]]; then
  node_guard
  if [[ $action == setup ]]; then
    materials
    if [[ ! -s $dir/boot-before.txt ]]; then stage_node; else verify_package; fi
    question
  else
    check_3
    echo 'PASS Q3'
  fi
  exit
fi
need kubectl
ctx=$(kubectl config current-context)
[[ -n $ctx ]] || die 'First select a disposable Kubernetes playground.'
echo "CKA PRACTICE  /  Q$n    $ctx"
if [[ $n == 6 ]]; then
  [[ $ctx == kind-harbor-net ]] || die 'Q6 requires a separate CNI-free cluster. Run bash q6 --q for creation steps.'
  k get node harbor-net-control-plane -o name >/dev/null
fi
stamp="$dir/.practice-uid"
[[ ! -L $stamp ]] || die "Unexpected symbolic link at $stamp"
uid=$(k get namespace "$home" --ignore-not-found -o 'jsonpath={.metadata.uid}')
owned=false
if [[ -n $uid && -s $stamp && $(<"$stamp") == "$uid" ]]; then owned=true; fi

wait_for_starter() {
  local dep
  case $n in
    2) k -n radar rollout status deploy/beacon --timeout=300s ;;
    4|5|8|9|12|15) k -n "$home" rollout status deployment --timeout=300s ;;
    14) for dep in cert-manager cert-manager-webhook cert-manager-cainjector; do
          k -n cert-manager rollout status "deploy/$dep" --timeout=300s
        done ;;
  esac
}
if [[ $action == setup ]]; then
  if [[ $owned == true ]]; then
    echo 'Keeping your current attempt.'
  else
    case $n in
      2) need helm; need curl; notice='Install Traefik if missing';;
      6) notice='Prepare the empty network lab';;
      7) ready local-path-storage local-path-provisioner
         expect "$(jp '{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}' sc standard)" true 'Starting default StorageClass'
         notice='Prepare the local-path default storage exercise';;
      9) notice='Create two lab PriorityClasses';;
      10) need helm; notice='Create the three Argo CD CRDs';;
      11) notice='Create a retained hostPath PV for a disposable database';;
      12) need helm; need curl; need openssl; notice='Install Traefik, Envoy Gateway and a lab GatewayClass';;
      13) notice='Create three namespaces for live network policy tests';;
      14) notice='Install cert-manager if missing';;
      15) need openssl; need curl; notice='';;
      *) notice='';;
    esac
    if [[ -n $notice ]]; then confirm "$notice on disposable cluster $ctx?"; fi
    materials
    setup_question
    uid=$(jp '{.metadata.uid}' namespace "$home")
    [[ -n $uid ]] || die 'Could not identify the lab namespace.'
    printf '%s\n' "$uid" > "$stamp"
  fi
  wait_for_starter
  question
  exit
fi
[[ $owned == true ]] || die "Use the same cluster and folder as setup. Run bash q$n --s first."
if [[ $action == check ]]; then
  "check_$n"
  echo "PASS Q$n  |  All automated checks passed."
  exit
fi
if [[ $action == cutover ]]; then
  k -n quay get ingress dock -o name >/dev/null || die 'The previous Ingress is missing. Run --reset to practise the cutover again.'
  check_12 before
  k -n quay delete ingress dock
  check_12
  echo 'PASS Q12 before and after cutover'
  exit
fi
# Reset only known exercise resources, never a whole namespace or controller.
confirm "Reset Q$n on $ctx? This discards the current lab answer."
materials
case $n in
  2) k -n radar delete ingress signal --ignore-not-found ;;
  4|5|8|9|15)
    case $n in
      4) dep=bulletin;; 5) dep=recorder;;
      8) dep=kiosk; k -n lobby delete svc kiosk-public --ignore-not-found ;;
      9) dep=courier;;
      15) dep=checkpoint; k -n customs delete cm gate-config --ignore-not-found ;;
    esac
    k -n "$home" delete deploy "$dep" --ignore-not-found
    if [[ $n == 9 ]]; then k delete priorityclass harbor-expedite --ignore-not-found; fi
    awk -v dep="$dep" 'function flush(){if ((doc ~ /kind: Deployment\n/ && index(doc,"  name: "dep"\n")) || doc ~ /kind: ConfigMap\n/) print "---\n"doc; doc=""} /^---/{flush();next} {doc=doc $0"\n"} END{flush()}' "$dir/start.yaml" | k create -f -
    ;;
  7) expect "$(jp '{range .items[?(@.spec.storageClassName=="dock-local")]}{.metadata.name}{end}' pvc -A)" '' 'No claims using dock-local'
     k annotate sc standard storageclass.kubernetes.io/is-default-class=true --overwrite
     k delete sc dock-local --ignore-not-found ;;
  10) need helm
      if [[ $(h list -n bridge --all --filter '^captain$' -q) == captain ]]; then h uninstall captain -n bridge; fi
      if [[ -f $dir/rendered.yaml ]]; then mv "$dir/rendered.yaml" "$dir/rendered.yaml.$$.bak"; fi ;;
  12) if [[ -z $(k -n quay get ingress dock --ignore-not-found -o name) ]]; then k create -f "$dir/legacy.yaml"; fi
      k -n quay delete httproute cargo --ignore-not-found
      k -n quay delete gateway breakwater --ignore-not-found ;;
  13) k -n vault delete networkpolicy entry-amber entry-indigo entry-jade --ignore-not-found ;;
  14) for f in "$dir/definitions.txt" "$dir/subject.txt"; do
        if [[ -f $f ]]; then mv "$f" "$f.$$.bak"; fi
      done ;;
esac
wait_for_starter
question
