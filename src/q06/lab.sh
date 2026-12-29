task() {
  cat <<'TASK'
- Install one CNI from YAML manifests. Do not use Helm.
- Pods need connectivity and NetworkPolicy enforcement. Choose the option that provides both.
  Flannel v0.26.1: https://github.com/flannel-io/flannel/releases/download/v0.26.1/kube-flannel.yml
  Calico v3.32.0: https://raw.githubusercontent.com/projectcalico/calico/v3.32.0/manifests/tigera-operator.yaml
TASK
}
hints=(
  'Which plugin enforces policy as well as providing Pod connectivity?'
  'Check the operator CRDs, operator readiness and the Installation IP pool in that order.'
)
home=default
shared=true
requires='Start on a fresh Ubuntu playground with Docker. Setup prepares an isolated cluster without a CNI.'
restart='Use a fresh Ubuntu playground and folder for another attempt. Do not remove the CNI from a running cluster.'
network_setup() {
  local current
  ensure_tool kubectl
  current=$(kubectl config current-context 2>/dev/null || true)
  if [[ $current == kind-cka-network ]]; then return; fi
  [[ -z $current ]] || die 'Use a fresh Ubuntu playground for Q6. Existing Kubernetes networking was left intact.'
  need docker
  ensure_tool kind
  confirm 'Create a disposable kind cluster named cka-network without a CNI?'
  cluster | kind create cluster --name cka-network --image kindest/node:v1.34.0 --config -
}
guard() {
  [[ $ctx == kind-cka-network ]] || die 'Select the isolated kind-cka-network context.'
  k get node cka-network-control-plane -o name >/dev/null
}
prepare() {
  absent ds kindnet -n kube-system
  absent deploy probe -n default
  absent deploy cka-server -n default
  local state
  state=$(jp '{.status.conditions[?(@.type=="Ready")].status}' node cka-network-control-plane)
  [[ $state != True ]] || die 'This node already has networking. Use a fresh Ubuntu session.'
  absent namespace tigera-operator
  start | k create -f -
  echo 'Pending Pods are expected until you install networking.'
}
calico_nodes() {
  local image numbers
  image=$(jp '{.spec.template.spec.containers[?(@.name=="calico-node")].image}' -n calico-system ds calico-node)
  numbers=$(jp '{.status.numberReady}/{.status.desiredNumberScheduled}' -n calico-system ds calico-node)
  [[ $image == *:v3.32.0 && $numbers =~ ^[1-9][0-9]*/ && ${numbers%/*} == "${numbers#*/}" ]] || die 'Calico v3.32.0 must be ready on all nodes'
  ok "Calico $numbers nodes ready"
}
enforcement() {
  local ip url
  ip=$(pod_ip default cka-server)
  url="http://$ip/"
  probe default probe "$url" 'Welcome to nginx'
  block | k create -f -
  trap 'k -n default delete networkpolicy cka-deny --ignore-not-found || exit 1' EXIT
  sleep 3
  probe default probe "$url" nginx deny
  k -n default delete networkpolicy cka-deny
  trap - EXIT
  sleep 3
  probe default probe "$url" 'Welcome to nginx'
}
operator_ready() {
  local owner
  ready tigera-operator tigera-operator
  owner=$(jp '{.metadata.labels.app\.kubernetes\.io/managed-by}|{.metadata.annotations.meta\.helm\.sh/release-name}' -n tigera-operator deployment tigera-operator)
  [[ $owner == *'|' && $owner != Helm* ]] || die 'Use the supplied operator manifest without Helm.'
}
grade() {
  item 'Tigera operator from manifests' operator_ready
  item 'Calico v3.32.0 on every node' calico_nodes
  item 'Destination ready' ready default cka-server
  item 'Probe ready' ready default probe
  item 'Connectivity before, during and after a deny policy' enforcement
}
