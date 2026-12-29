task() {
  cat <<'TASK'
- In spline-reticulator, edit Deployment front-end to declare 80/TCP on its nginx container.
- Expose that port through a NodePort Service named front-end-svc in the same namespace.
TASK
}
hints=(
  'Trace traffic from the node to the Service selector and the Pod port.'
  'Expose the Deployment and try the assigned port on a node InternalIP from inside the cluster.'
)
home=spline-reticulator
requires='A Kubernetes cluster with working NodePort networking.'
prepare() { start | k create -f -; }
wait_starter() { rollout spline-reticulator front-end; }
reset_lab() {
  k -n spline-reticulator delete svc front-end-svc --ignore-not-found
  restore_deployment front-end
}
listener() {
  local ports
  ports=$(jp '{range .spec.template.spec.containers[?(@.name=="nginx")].ports[*]}{.containerPort}/{.protocol}{" "}{end}' -n spline-reticulator deploy front-end)
  [[ " $ports" == *' 80/TCP '* ]] || die 'front-end must declare TCP 80'
  ok 'front-end declares 80/TCP'
}
service_port() {
  local target named
  target=$(jp '{.spec.ports[?(@.port==80)].targetPort}' "${service[@]}")
  field TCP '{.spec.ports[?(@.port==80)].protocol}' "${service[@]}"
  if [[ $target == 80 ]]; then return; fi
  named=$(jp '{range .spec.template.spec.containers[?(@.name=="nginx")].ports[*]}{.name}/{.containerPort}/{.protocol}{" "}{end}' -n spline-reticulator deploy front-end)
  [[ -n $target && " $named" == *" $target/80/TCP "* ]] || die "Service port 80 must target nginx TCP 80. Found ${target:-no target}."
}
node_probe() {
  local nodeport ip
  nodeport=$(jp '{.spec.ports[?(@.port==80)].nodePort}' -n spline-reticulator svc front-end-svc)
  ip=$(jp '{.items[0].status.addresses[?(@.type=="InternalIP")].address}' nodes)
  [[ $nodeport =~ ^[0-9]+$ && -n $ip ]] || die 'Missing node IP or allocated port'
  probe spline-reticulator front-end "http://$ip:$nodeport/" 'Welcome to nginx'
}
grade() {
  local -a service=(-n spline-reticulator svc front-end-svc)
  item 'Front end ready' ready spline-reticulator front-end
  item 'Declared TCP port' listener
  item 'Service type' field NodePort '{.spec.type}' "${service[@]}"
  item 'Service selector' field front-end '{.spec.selector.app}' "${service[@]}"
  item 'Service port, target and protocol' service_port
  item 'Probe reaches nginx through NodePort' node_probe
}
