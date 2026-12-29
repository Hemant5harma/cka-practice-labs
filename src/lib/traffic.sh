pod_ip() {
  local ip
  ip=$(jp '{.items[0].status.podIP}' -n "$1" pods -l "app=$2")
  [[ -n "$ip" ]] || die "No Pod IP for $1/$2"
  printf '%s' "$ip"
}
probe() {
  local ns=$1 name=$2 url=$3 marker=$4 mode=${5:-allow} response
  local resource="deploy/$name"
  if [[ $name == guest || $name == outsider ]]; then resource="pod/$name"; fi
  if response=$(k -n "$ns" exec "$resource" -- wget -T 3 -qO- "$url" 2>&1); then
    [[ $mode == allow ]] || die "Unexpected access from $ns/$name"
    [[ $response == *"$marker"* ]] || die "Wrong response for $ns/$name"
    ok "$ns/$name reached the expected backend"
  elif [[ $mode == deny && "$response" == *wget:* && "$response" =~ (timed[[:space:]]out|timeout) ]]; then
    ok "$ns/$name blocked by timeout"
  else
    die "Probe from $ns/$name failed: $response"
  fi
}
