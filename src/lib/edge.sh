# Use the existing system namespace. The two controllers are distinct so that
# the original Ingress can never answer the new Gateway's verification request.
controller() {
  local name=$1
  shift
  if [[ -z $(k -n kube-system get deploy "$name" --ignore-not-found -o name) ]]; then
    h install "$name" traefik --repo https://traefik.github.io/charts --version 37.1.1 \
      -n kube-system --skip-crds --set fullnameOverride="$name" --set service.type=ClusterIP \
      --set providers.kubernetesCRD.enabled=false --set ingressRoute.dashboard.enabled=false \
      "$@" > "$tmp/helm.log"
  fi
  rollout kube-system "$name"
}
edge_setup() {
  controller cka-ingress --set ingressClass.name=traefik --set ingressClass.isDefaultClass=false
}
