# Read actual API fields. Don't execute or parse arbitrary user commands.
check_1() {
  local ref fields cpu
  ref=$(jp '{.spec.scaleTargetRef.apiVersion}/{.spec.scaleTargetRef.kind}/{.spec.scaleTargetRef.name}' -n tide hpa forecast-scale)
  expect "$ref" apps/v1/Deployment/forecast 'HPA target'
  fields=$(jp '{.spec.minReplicas}/{.spec.maxReplicas}/{.spec.behavior.scaleDown.stabilizationWindowSeconds}' -n tide hpa forecast-scale)
  expect "$fields" '2/5/45' 'Minimum, maximum and downscale window'
  expect "$(jp '{range .spec.metrics[*]}{.type}/{.resource.name}/{.resource.target.type}/{.resource.target.averageUtilization}{end}' -n tide hpa forecast-scale)" Resource/cpu/Utilization/60 'CPU utilization target'
  cpu=$(gt '{{range .status.conditions}}{{if eq .type "ScalingActive"}}{{.status}}{{end}}{{end}}/{{range .status.currentMetrics}}{{with .resource}}{{if eq .name "cpu"}}{{.current.averageUtilization}}{{end}}{{end}}{{end}}' -n tide hpa forecast-scale)
  [[ $cpu =~ ^True/[0-9]+$ ]] || die 'No active CPU reading yet. Inspect kubectl -n tide describe hpa and kubectl top pods.'
  ok "CPU reading ${cpu#*/}%"
  ready tide forecast
}
check_2() {
  need curl
  local rule
  rule=$(jp '{.spec.ingressClassName}/{range .spec.rules[*]}{.host}{range .http.paths[*]}{.path}/{.pathType}/{.backend.service.name}/{.backend.service.port.number}{end}{end}' -n radar ingress signal)
  expect "$rule" traefik/radar.harbor.test/status/Prefix/beacon/8090 'Ingress class, host, path and Service port'
  forward harbor-edge traefik 80
  http_probe "http://127.0.0.1:$local_port/status" harbor-beacon -H 'Host: radar.harbor.test'
}
check_4() {
  local fmt
  ready press bulletin 3
  fmt='{.name}/{.resources.requests.cpu}/{.resources.requests.memory}/{.resources.limits.cpu}/{.resources.limits.memory}'
  expect "$(jp "{range .spec.template.spec.containers[*]}$fmt{end}" -n press deploy bulletin)" bulletin/250m/256Mi/600m/512Mi 'Application requests and limits'
  expect "$(jp "{range .spec.template.spec.initContainers[*]}$fmt{end}" -n press deploy bulletin)" prepare/250m/256Mi/600m/512Mi 'Init requests and limits'
}
check_5() {
  local commands writer reader va vb log1 log2 pod
  ready ledger recorder 1
  expect "$(gt '{{len .spec.template.spec.containers}}' -n ledger deploy recorder)" 2 'Two containers'
  commands='{.image}|{.command[*]}{range .args[*]}{" "}{@}{end}|{.env[*]}'
  writer=$(jp "{range .spec.template.spec.containers[?(@.name==\"recorder\")]}$commands{end}" -n ledger deploy recorder)
  expect "$writer" 'busybox:1.37|sh -c while true; do echo "ship $(date +%s)" >> /var/log/cargo.log; sleep 2; done|' 'Writer preserved'
  reader=$(jp "{range .spec.template.spec.containers[?(@.name==\"reader\")]}$commands{end}" -n ledger deploy recorder)
  expect "$reader" 'busybox:1.37|/bin/sh -c tail -n+1 -f /var/log/cargo.log|' 'Reader image and command'
  va=$(jp '{.spec.template.spec.containers[?(@.name=="recorder")].volumeMounts[?(@.mountPath=="/var/log")].name}' -n ledger deploy recorder)
  vb=$(jp '{.spec.template.spec.containers[?(@.name=="reader")].volumeMounts[?(@.mountPath=="/var/log")].name}' -n ledger deploy recorder)
  [[ -n $va && $va == "$vb" ]] || die 'Both containers need the same mount at /var/log'
  expect "$(gt "{{range .spec.template.spec.volumes}}{{if eq .name \"$va\"}}{{range \$k, \$v := .}}{{if eq \$k \"emptyDir\"}}yes{{end}}{{end}}{{end}}{{end}}" -n ledger deploy recorder)" yes 'Shared emptyDir'
  pod=$(gt '{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}} {{end}}{{end}}' -n ledger pods -l app=recorder)
  pod=${pod% }
  [[ -n $pod && $pod != *' '* ]] || die 'Waiting for exactly one current recorder Pod. Retry after rollout.'
  log1=$(k -n ledger logs "$pod" -c reader --tail=1)
  sleep 4
  log2=$(k -n ledger logs "$pod" -c reader --tail=1)
  [[ "$log2" =~ ^ship[[:space:]][0-9]+$ && "$log1" != "$log2" ]] || die 'Reader has no new timestamp. Check writer and mounts.'
  ok 'Log stream is advancing'
}
check_6() {
  local image numbers url
  ready tigera-operator tigera-operator
  image=$(jp '{.spec.template.spec.containers[?(@.name=="calico-node")].image}' -n calico-system ds calico-node)
  numbers=$(jp '{.status.numberReady}/{.status.desiredNumberScheduled}' -n calico-system ds calico-node)
  [[ $image == *:v3.32.0 && $numbers =~ ^[1-9][0-9]*/ && ${numbers%/*} == "${numbers#*/}" ]] || die 'Calico v3.32.0 must be ready on all nodes'
  ok "Calico $numbers nodes ready"
  expect "$(jp '{.spec.calicoNetwork.ipPools[0].cidr}' installation.operator.tigera.io default)" 192.168.0.0/16 'Pod network'
  ready channel pier
  ready channel probe
  url="http://$(pod_ip channel pier)/"
  probe channel probe "$url" 'Welcome to nginx'
  k create -f q06/block.yaml
  rule_owned=1
  sleep 3
  probe channel probe "$url" nginx deny
  k -n channel delete networkpolicy close-pier
  rule_owned=0
  sleep 3
  probe channel probe "$url" 'Welcome to nginx'
}
check_7() {
  local defaults
  expect "$(jp '{.provisioner}|{.volumeBindingMode}' sc dock-local)" 'rancher.io/local-path|WaitForFirstConsumer' 'Provisioner and delayed binding'
  defaults=$(gt '{{range .items}}{{with .metadata.annotations}}{{if or (eq (index . "storageclass.kubernetes.io/is-default-class") "true") (eq (index . "storageclass.beta.kubernetes.io/is-default-class") "true")}}YES{{end}}{{end}}{{end}}' sc)
  expect "$defaults" YES 'Exactly one default'
  expect "$(jp '{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}' sc dock-local)" true 'dock-local is default'
  k get sc standard -o name >/dev/null
  ready local-path-storage local-path-provisioner
}
check_8() {
  local ports ip nodeport
  ready lobby kiosk
  ports=$(jp '{range .spec.template.spec.containers[?(@.name=="kiosk")].ports[*]}{.containerPort}/{.protocol}{" "}{end}' -n lobby deploy kiosk)
  [[ " $ports" == *' 80/TCP '* ]] || die 'kiosk must declare TCP 80'
  ok 'kiosk declares 80/TCP'
  expect "$(jp '{.spec.type}/{.spec.selector.app}/{range .spec.ports[*]}{.port}/{.targetPort}/{.protocol}{end}' -n lobby svc kiosk-public)" NodePort/kiosk/80/80/TCP 'NodePort selector and port mapping'
  nodeport=$(jp '{.spec.ports[0].nodePort}' -n lobby svc kiosk-public)
  ip=$(jp '{.items[0].status.addresses[?(@.type=="InternalIP")].address}' nodes)
  [[ $nodeport =~ ^[0-9]+$ && -n $ip ]] || die 'Missing node IP or allocated port'
  probe lobby probe "http://$ip:$nodeport/" 'Welcome to nginx'
}
check_9() {
  local base
  base=$(highest_priority)
  expect "$(jp '{.value}' priorityclass harbor-routine)" 310 'Original routine priority'
  expect "$(jp '{.value}' priorityclass harbor-urgent)" 820 'Original urgent priority'
  expect "$(jp '{.value}/{.preemptionPolicy}' priorityclass harbor-expedite)" "$((base-1))/PreemptLowerPriority" 'Priority value and preemption'
  [[ "$(jp '{.globalDefault}' priorityclass harbor-expedite)" != true ]] || die 'Class must be non-default'
  ready dispatch courier 1
  expect "$(jp '{.spec.template.spec.priorityClassName}' -n dispatch deploy courier)" harbor-expedite 'New priority on courier'
  expect "$(jp '{.metadata.generation}/{.spec.replicas}' -n dispatch deploy board)" 1/1 'Board unchanged'
  ready dispatch board 1
}

