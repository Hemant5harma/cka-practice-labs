# Start only the exercises requested. Never replace an existing namespace.
argo_url=https://argoproj.github.io/argo-helm
new_certificate() {
  local space=$1 host="$1.harbor.test"
  openssl req -x509 -nodes -newkey rsa:2048 -days 7 -keyout "$tmp/key" -out "$tmp/crt" \
    -subj "/CN=$host" -addext "subjectAltName=DNS:$host" 2>"$tmp/cert.log" ||
    { cat "$tmp/cert.log" >&2; die 'Certificate generation failed'; }
  k -n "$space" create secret tls "$space-tls" --key "$tmp/key" --cert "$tmp/crt"
}
edge_setup() {
  local present
  present=$(k get namespace harbor-edge --ignore-not-found -o name)
  if [[ -z "$present" ]]; then
    need helm
    h install traefik traefik --repo https://traefik.github.io/charts --version 37.1.1 \
      -n harbor-edge --create-namespace --set service.type=ClusterIP
  fi
  k -n harbor-edge rollout status deploy/traefik --timeout=300s
}
setup_question() {
  local ns x present maximum
  case $n in
    1) ns=tide;; 2) ns=radar;; 3) stage_node; return;; 4) ns=press;; 5) ns=ledger;;
    6) ns=channel;; 7|14) ns='';; 8) ns=lobby;; 9) ns=dispatch;; 10) ns=bridge;;
    11) ns=archive;; 12) ns=quay;; 13) ns='fleet vault visitor';; 15) ns=customs;;
  esac
  for x in $ns; do absent namespace "$x"; done
  case $n in
    1)
      present=$(k -n kube-system get deploy metrics-server --ignore-not-found -o name)
      if [[ -z "$present" ]]; then
        k create -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.8.0/components.yaml
        k -n kube-system patch deploy metrics-server --type=json \
          -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
      fi
      ;;
    2) edge_setup;;
    6)
      absent ds kindnet -n kube-system
      absent namespace tigera-operator
      ;;
    7)
      expect "$(jp '{.provisioner}' sc standard)" rancher.io/local-path 'Kind provisioner'
      absent sc dock-local
      return;;
    9)
      for x in harbor-routine harbor-urgent harbor-expedite; do absent priorityclass "$x"; done
      maximum=$(highest_priority)
      (( maximum < 820 )) || die 'Use a clean cluster without higher user classes.'
      ;;
    10)
      need helm
      # Extract whole CRD documents only from this pinned chart's Helm stream.
      h template captain argo-cd --repo "$argo_url" --namespace bridge --version 7.7.3 |
        awk 'function flush() {if (crd) {print "---"; printf "%s",doc; count++} doc=""; crd=0}
             /^---[[:space:]]*$/ {flush(); next}
             /^kind: CustomResourceDefinition[[:space:]]*$/ {crd=1}
             {doc=doc $0 "\n"} END {flush(); if(count!=3) exit 1}' >"$tmp/crds.yaml"
      for x in applications applicationsets appprojects; do absent crd "$x.argoproj.io"; done
      k create -f "$tmp/crds.yaml"
      ;;
    11) absent pv archive-disk;;
    12)
      need openssl; need helm
      edge_setup
      present=$(k get namespace envoy-gateway-system --ignore-not-found -o name)
      if [[ -z "$present" ]]; then
        h install eg oci://docker.io/envoyproxy/gateway-helm --version v1.6.1 \
          -n envoy-gateway-system --create-namespace --timeout 12m
      fi
      absent gatewayclass harbor-eg
      k create -f "$dir/class.yaml"
      ;;
    13) echo 'This lab requires a CNI that enforces NetworkPolicy.';;
    14)
      present=$(k get ns cert-manager --ignore-not-found -o name)
      if [[ -z "$present" ]]; then
        k create -f https://github.com/cert-manager/cert-manager/releases/download/v1.19.1/cert-manager.yaml
      fi
      return;;
    15) need openssl;;
  esac
  k create -f "$dir/start.yaml"
  case $n in
    11)
      # A binary-safe, one-use password is passed via a private file, never an argument.
      od -An -N24 -tx1 /dev/urandom | tr -d ' \n\r' > "$tmp/password"
      [[ $(wc -c <"$tmp/password") -eq 48 ]] || die 'Could not create database credential'
      k -n archive create secret generic database-login --from-file="password=$tmp/password"
      ;;
    12) new_certificate quay; k create -f "$dir/legacy.yaml";;
    13)
      for x in fleet/scanner fleet/guest visitor/scanner vault/stock; do
        k -n "${x%/*}" rollout status "deploy/${x#*/}" --timeout=600s
      done
      stock_traffic allow
      ;;
    15) new_certificate customs;;
  esac
}

