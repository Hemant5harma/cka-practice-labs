
question() {
  printf '\n%s\n\n' "$title"
  task
  printf '\nEnvironment: %s\n' "$requires"
  printf '\n  bash q%s           Read again\n' "$n"
  printf '  bash q%s check     Grade your work\n' "$n"
  printf '  bash q%s hint      Get a clue\n' "$n"
  printf '  bash q%s solution  Read the worked solution\n' "$n"
  printf '  bash q%s reset     Restart or show recovery steps\n' "$n"
  printf '  bash q%s setup     Prepare or resume this lab\n' "$n"
}
help_text() {
  echo "$title"
  echo "$requires"
  echo "Usage: bash q$n [command]"
  cat <<'HELP'
  question  --q   --question   Read the task (default)
  setup     --s   --setup      Prepare or resume the exercise
  check     --c   --check      Grade your work
  hint [1|2]      --hint       Show a clue, then a more specific one
  solution  --so  --solution   Print the worked solution without applying it
  reset     --r   --reset      Restore the starter or show restart steps
  help      --h   --help       Show commands
HELP
  if (( n == 12 )); then echo '  cutover         --cutover    Verify, retire the old Ingress and retest'; fi
}
cleanup() {
  if [[ $tmp == .harbor.???????? && -d $tmp ]]; then
    rm -f -- "$tmp"/*
    rmdir "$tmp"
  fi
}
main() {
  local action= ctx uid stamp owned=false tool
  case ${1:-question} in
    hint|--hint)
      (( $# <= 2 )) && [[ ${2:-1} =~ ^[12]$ ]] || die "Use bash q$n hint 1 or bash q$n hint 2."
      echo "Hint ${2:-1}  ${hints[${2:-1}-1]}"
      if [[ ${2:-1} == 1 ]]; then echo "More help: bash q$n hint 2"; fi
      return;;
  esac
  (( $# <= 1 )) || die "Use one command. Run bash q$n help."
  case ${1:-question} in
    --h|--help|-h|help) help_text; return;;
    --q|--question|show|question) question; return;;
    --so|--solution|solution) solution; return;;
    --s|--setup|setup) action=setup;;
    --c|--check|check) action=check;;
    --r|--reset|reset) action=reset;;
    cutover|--cutover) (( n == 12 )) || die 'Only Q12 supports cutover.'; action=cutover;;
    solve) declare -F solve >/dev/null || die "Use bash q$n solution."; action=solve;;
    *) die "Unknown command. Run bash q$n help.";;
  esac
  if [[ $action == reset && -n ${restart:-} ]]; then echo "$restart"; return; fi
  [[ ! -L $dir ]] || die "Unexpected symbolic link at $dir"
  tmp=$(mktemp -d .harbor.XXXXXXXX)
  trap cleanup EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  if (( n == 3 )); then
    node_guard
    case $action in
      setup) prepare; question;;
      check) report;;
      solve) solve;;
    esac
    return
  fi
  if [[ $action == setup && $n == 6 ]]; then network_setup; fi
  need kubectl
  ctx=$(kubectl config current-context) || die "Select a disposable Kubernetes cluster. $requires"
  [[ -n $ctx ]] || die 'Select a disposable Kubernetes cluster.'
  echo "Q$n  /  Context $ctx"
  if (( n == 6 )); then guard; fi
  stamp="$dir/.practice-uid"
  [[ ! -L $stamp ]] || die "Unexpected symbolic link at $stamp"
  uid=$(jp '{.metadata.uid}' namespace "$home" --ignore-not-found)
  if [[ -n $uid && -s $stamp && $(<"$stamp") == "$uid" ]]; then owned=true; fi
  if [[ $action == setup ]]; then
    for tool in ${tools:-}; do
      if [[ $tool == helm ]]; then ensure_tool helm; else need "$tool"; fi
    done
    if [[ $owned == true ]]; then
      echo 'Keeping your current attempt.'
    else
      [[ ! -e $stamp ]] || die 'Different cluster or namespace. Use a fresh folder to protect the previous attempt.'
      if [[ -n $uid && ${shared:-false} != true ]]; then
        die "Namespace $home already exists. Use the original lab folder or a fresh playground."
      fi
      if [[ -n ${notice:-} ]]; then confirm "$notice on disposable cluster $ctx?"; fi
      materials
      prepare
      uid=$(jp '{.metadata.uid}' namespace "$home")
      [[ -n $uid ]] || die 'Could not identify the lab namespace.'
      (set -C; printf '%s\n' "$uid" > "$stamp")
    fi
  else
    [[ $owned == true ]] || die "Use the original cluster and folder. Start with bash q$n setup."
    case $action in
      check) report; return;;
      solve) solve; return;;
      cutover) cutover; return;;
      reset)
        confirm "Reset Q$n on $ctx? This discards the lab answer."
        materials
        reset_lab;;
    esac
  fi
  if declare -F wait_starter >/dev/null; then wait_starter; fi
  echo "Q$n setup complete."
  question
}
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
