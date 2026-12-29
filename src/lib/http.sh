pf=""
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
forward() {
  trap stop_forward EXIT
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
  gt '{{index .data "tls.crt" | base64decode}}' -n "$1" secret "${2:-$1-tls}" > "$tmp/lab.crt"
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

# Inside Killercoda, ClusterIPs are routable from the control plane. Only
# create a mapping on that VM after opt-in. Other hosts use port forwarding.
lab_host() {
  local host=$1 ns=$2 service=$3 ip
  ip=$(jp '{.spec.clusterIP}' -n "$ns" service "$service")
  [[ -n $ip && $ip != None ]] || die "No ClusterIP for $ns/$service."
  echo "$host uses $ns/$service ($ip)."
  if [[ -w /etc/hosts && ( -e /etc/killercoda || -f /etc/kubernetes/manifests/kube-apiserver.yaml ) ]]; then
    if awk -v h="$host" '{for(i=2;i<=NF;i++) if($i==h) found=1} END{exit !found}' /etc/hosts; then
      echo "Keeping the existing hosts entry for $host. Check that it resolves to $ip."
    else
      local reply
      printf 'Map %s to %s in this disposable VM’s /etc/hosts? [y/N] ' "$host" "$ip"
      if read -r reply && [[ $reply == [yY] || $reply == [yY][eE][sS] ]]; then
        printf '\n%s %s # cka-q%s\n' "$ip" "$host" "$n" >> /etc/hosts
        return
      fi
    fi
  fi
  echo 'To test from a cluster node without changing DNS, run this after solving.'
  case $n in
    2) echo "curl -i --resolve $host:80:$ip http://$host/echo";;
    12) echo "curl -k --resolve $host:443:$ip https://$host";;
    15) echo "curl --tls-max 1.2 --resolve $host:443:$ip https://$host";;
  esac
}
