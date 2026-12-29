task() {
  cat <<'TASK'
- Inspect Ingress web in default. Preserve its HTTPS listener and TLS certificate for gateway.web.k8s.local.
- Create Gateway web-gateway and HTTPRoute web-route in default with the same hostname, path and backend.
- Before removing Ingress web, confirm the new endpoint works:
  curl -k https://gateway.web.k8s.local
- Retire web only after a successful test. You can use bash q12 cutover to verify and remove it.
TASK
}
hints=(
  'Compare the Ingress host, path, Service port and Secret with your new listener and route.'
  'Look for Accepted and ResolvedRefs. Test the Gateway Service directly before cutover.'
)
home=default
shared=true
requires='Helm, OpenSSL, curl and the Gateway API. Setup supplies the controllers.'
tools='helm openssl curl'
notice='Prepare Traefik Ingress and Gateway API controllers and a local certificate'
prepare() {
  absent -n default ingress web
  absent -n default deploy manifest
  absent -n default service manifest
  absent -n default secret web-tls
  edge_setup
  if [[ -z $(k get crd gateways.gateway.networking.k8s.io --ignore-not-found -o name) ]]; then
    k create -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.3.0/standard-install.yaml
  fi
  k wait --for=condition=Established --timeout=90s crd/gateways.gateway.networking.k8s.io crd/httproutes.gateway.networking.k8s.io
  absent -n default gateway web-gateway
  absent -n default httproute web-route
  controller cka-gateway --set ingressClass.enabled=false --set providers.kubernetesIngress.enabled=false \
    --set providers.kubernetesGateway.enabled=true --set gateway.enabled=false --set ports.websecure.port=443 \
    --set 'securityContext.capabilities.add[0]=NET_BIND_SERVICE'
  start | k create -f -
  new_certificate default gateway.web.k8s.local web-tls
  legacy | k create -f -
}
wait_starter() { rollout default manifest; lab_host gateway.web.k8s.local kube-system cka-gateway; }
reset_lab() {
  local original
  original=$(k -n default get ingress web --ignore-not-found -o name)
  if [[ -z $original ]]; then legacy | k create -f -; fi
  k -n default delete httproute web-route --ignore-not-found
  k -n default delete gateway web-gateway --ignore-not-found
}
gw=(-n default gateway web-gateway)
rt=(-n default httproute web-route)
check_listener() {
  local listener
  listener=$(jp '{.spec.gatewayClassName}{range .spec.listeners[?(@.port==443)]}/{.port}/{.protocol}/{.hostname}/{.tls.mode}/{.tls.certificateRefs[0].name}{end}' "${gw[@]}")
  expect "$listener" traefik/443/HTTPS/gateway.web.k8s.local/Terminate/web-tls 'HTTPS listener and certificate reference'
}
check_status() {
  local status
  status=$(jp '{range .status.conditions[*]}{.type}={.status}:{.reason}{" "}{end}' "${gw[@]}")
  [[ $status == *Accepted=True:* ]] || die 'Gateway has not been accepted'
  if [[ $status == *Programmed=False:AddressNotAssigned* ]]; then
    echo '  INFO Local cluster has no external address. Testing the Gateway Service directly.'
  elif [[ $status != *Programmed=True:* ]]; then die "Gateway programming problem: $status"; fi
}
check_cond() {
  local cond listener
  listener=$(jp '{.spec.listeners[?(@.port==443)].name}' "${gw[@]}")
  [[ $listener =~ ^[a-z0-9.-]+$ ]] || die 'Missing listener on 443.'
  cond=$(jp '{range .status.listeners[?(@.name=="'"$listener"'")].conditions[*]}{.type}={.status}{" "}{end}' "${gw[@]}")
  [[ $cond == *Programmed=True* && $cond == *ResolvedRefs=True* ]] || die 'Listener not programmed or unresolved references'
  ok 'Listener programmed and references resolved'
}
check_parent() {
  local parent
  parent=$(jp '{range .status.parents[?(@.parentRef.name=="web-gateway")].conditions[*]}{.type}={.status}{" "}{end}' "${rt[@]}")
  [[ $parent == *Accepted=True* && $parent == *ResolvedRefs=True* ]] || die 'Route not accepted by web-gateway or unresolved backend'
  ok 'Route accepted and references resolved'
}
check_route() {
  local route
  route=$(jp '{.spec.hostnames[*]}|{range .spec.rules[*]}{range .matches[*]}{.path.type}{.path.value}{end}|{range .backendRefs[*]}{.name}:{.port}{end}{end}' "${rt[@]}")
  expect "$route" 'gateway.web.k8s.local|PathPrefix/|manifest:8091' 'Preserved path and Service'
}
check_svc() {
  cert default web-tls
  forward kube-system cka-gateway 443
  http_probe "https://gateway.web.k8s.local:$local_port/" web-ok \
    --cacert "$tmp/lab.crt" --resolve "gateway.web.k8s.local:$local_port:127.0.0.1"
}
retired() {
  local ingress
  ingress=$(k -n default get ingress web --ignore-not-found -o name)
  [[ -z $ingress ]] || die 'web is still present. Once HTTPS works, run bash q12 cutover.'
}
grade() {
  need curl
  item 'HTTPS listener' check_listener
  item 'Gateway accepted' check_status
  item 'Listener ready' check_cond
  item 'Route accepted' check_parent
  item 'Hostname, prefix and backend' check_route
  item 'Verified HTTPS through the Gateway' check_svc
  if [[ ${1:-after} == after ]]; then item 'Old Ingress retired' retired; fi
}
cutover() {
  k -n default get ingress web -o name >/dev/null || die 'Old Ingress missing. Use bash q12 reset to practise again.'
  report before
  k -n default delete ingress web
  report after
}
