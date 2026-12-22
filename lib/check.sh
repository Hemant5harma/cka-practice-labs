# Compare manifest identities with kubectl's YAML reader. Omit Helm hook jobs.
inventory() {
  local format
  format='{{if eq .kind "CustomResourceDefinition"}}UNEXPECTED-CRD{{"\n"}}{{else}}{{if not (and .metadata.annotations (index .metadata.annotations "helm.sh/hook"))}}{{.kind}}/{{or .metadata.namespace "bridge"}}/{{.metadata.name}}{{"\n"}}{{end}}{{end}}'
  k create --dry-run=client --validate=false -n bridge -f "$1" -o "go-template=$format" | sort
}
check_10() {
  need helm
  local x
  [[ -s lab10/rendered.yaml ]] || die 'Missing lab10/rendered.yaml'
  h repo list | awk -v url="$argo_url" '$1=="argo" && ($2==url || $2==url"/"){ok=1} END{exit !ok}' || die 'Missing official argo repository'
  ok 'Official argo repository'
  h list -n bridge --deployed --filter '^captain$' | awk '$1=="captain" && $2=="bridge" && /argo-cd-7[.]7[.]3[[:space:]]/{ok=1} END{exit !ok}' || die 'Expected captain with argo-cd-7.7.3 deployed in bridge'
  ok 'Pinned captain release deployed'
  h get values captain -n bridge -o yaml | awk '/^[^ ]/ {crds=($0 ~ /^crds:[[:space:]]*$/)} crds && /^  install: false[[:space:]]*$/ {off=1} END{exit !off}' || die 'Expected crds.install=false in Helm values'
  ok 'Release disables CRDs'
  h get manifest captain -n bridge > "$tmp/live.yaml"
  inventory lab10/rendered.yaml > "$tmp/render"
  inventory "$tmp/live.yaml" > "$tmp/live"
  if grep -q 'UNEXPECTED-CRD' "$tmp/live" "$tmp/render"; then die 'CRDs present in rendered or installed resources'; fi
  [[ $(wc -l < "$tmp/render") -gt 10 ]] || die 'Incomplete rendered inventory'
  diff -u "$tmp/live" "$tmp/render" || die 'Rendered inventory differs from the release'
  for x in applications applicationsets appprojects; do k get crd "$x.argoproj.io" -o name >/dev/null; done
  ok 'Matching inventories, CRDs preinstalled and absent from release'
  ready bridge captain-argocd-server
}
check_11() {
  local mount claim
  expect "$(jp '{.spec.persistentVolumeReclaimPolicy}/{.spec.capacity.storage}/{.spec.claimRef.namespace}/{.spec.claimRef.name}' pv archive-disk)" 'Retain/1Gi/archive/records' 'Original retained PV and claim'
  expect "$(jp '{.spec.volumeName}|{.spec.storageClassName}|{.spec.accessModes[*]}|{.spec.resources.requests.storage}|{.status.phase}' -n archive pvc records)" \
    'archive-disk||ReadWriteOnce|512Mi|Bound' 'Classless 512Mi RWO claim bound to archive-disk'
  ready archive catalog 1
  expect "$(jp '{.spec.template.spec.containers[?(@.name=="catalog")].image}' -n archive deploy catalog)" 'mariadb:11.4' 'Starter database image'
  mount=$(jp '{.spec.template.spec.containers[?(@.name=="catalog")].volumeMounts[?(@.mountPath=="/var/lib/mysql")].name}' -n archive deploy catalog)
  [[ -n $mount ]] || die 'Missing MariaDB data mount'
  claim=$(jp "{.spec.template.spec.volumes[?(@.name==\"$mount\")].persistentVolumeClaim.claimName}" -n archive deploy catalog)
  expect "$claim" records 'Claim mounted in database data directory'
  k -n archive exec deploy/catalog -- healthcheck.sh --connect --innodb_initialized
  ok 'MariaDB accepts connections and InnoDB is initialized'
}
check_12() {
  need curl
  local listener status cond route parent svc
  local -a gw=(-n quay gateway breakwater) rt=(-n quay httproute cargo)
  listener=$(jp '{.spec.gatewayClassName}{range .spec.listeners[?(@.name=="secure")]}/{.port}/{.protocol}/{.hostname}/{.tls.mode}/{.tls.certificateRefs[0].name}{end}' "${gw[@]}")
  expect "$listener" harbor-eg/443/HTTPS/quay.harbor.test/Terminate/quay-tls 'HTTPS listener and certificate reference'
  status=$(jp '{range .status.conditions[*]}{.type}={.status}:{.reason}{" "}{end}' "${gw[@]}")
  [[ $status == *Accepted=True:* ]] || die 'Gateway has not been accepted'
  if [[ $status == *Programmed=False:AddressNotAssigned* ]]; then
    echo '  INFO Local kind has no public address. Testing the Envoy Service directly.'
  elif [[ $status != *Programmed=True:* ]]; then die "Gateway programming problem: $status"; fi
  cond=$(jp '{range .status.listeners[?(@.name=="secure")].conditions[*]}{.type}={.status}{" "}{end}' "${gw[@]}")
  [[ $cond == *Programmed=True* && $cond == *ResolvedRefs=True* ]] || die 'Listener not programmed or unresolved references'
  ok 'Listener programmed and references resolved'
  parent=$(jp '{range .status.parents[?(@.parentRef.name=="breakwater")].conditions[*]}{.type}={.status}{" "}{end}' "${rt[@]}")
  [[ $parent == *Accepted=True* && $parent == *ResolvedRefs=True* ]] || die 'Route not accepted by breakwater or unresolved backend'
  ok 'Route accepted and references resolved'
  route=$(jp '{.spec.hostnames[*]}|{range .spec.rules[*]}{range .matches[*]}{.path.type}{.path.value}{end}|{range .backendRefs[*]}{.name}:{.port}{end}{end}' "${rt[@]}")
  expect "$route" 'quay.harbor.test|PathPrefix/cargo|manifest:8091' 'Preserved path and Service'
  svc=$(jp '{.items[*].metadata.name}' -n envoy-gateway-system svc -l 'gateway.envoyproxy.io/owning-gateway-name=breakwater,gateway.envoyproxy.io/owning-gateway-namespace=quay')
  [[ -n $svc && $svc != *' '* ]] || die 'Expected one dedicated Envoy Service for quay/breakwater'
  cert quay
  forward envoy-gateway-system "$svc" 443
  http_probe "https://quay.harbor.test:$local_port/cargo" harbor-manifest \
    --cacert "$tmp/lab.crt" --resolve "quay.harbor.test:$local_port:127.0.0.1"
  stop_forward
  if [[ ${1:-after} == after ]]; then
    absent -n quay ingress dock
    ok 'Old Ingress retired'
  fi
}
check_13() {
  local name spec expected
  (cd lab13 && sha256sum -c - <<'HASHES'
b590090c11c2fad2ce7a1d3f52c0af13b4e70d6b198a8bd42f1d9cedf70a0e07  amber.yaml
abc4505e8c6ef6fb459cdc6355f5f3bf83671cf534e9d1d3e287ca14b1a2a9e0  indigo.yaml
d363f2599da63b8804a2daa879e85d5edce7eb1c92a649a3eb5df23b7315d794  jade.yaml
HASHES
  ) || die 'Restore all three policy samples unchanged'
  name=$(jp '{.items[*].metadata.name}' -n vault networkpolicy)
  expect "$name" entry-indigo 'One narrow policy in vault'
  expected=$(k create -f lab13/indigo.yaml --dry-run=client -o 'jsonpath={.spec}')
  spec=$(jp '{.spec}' -n vault networkpolicy entry-indigo)
  expect "$spec" "$expected" 'Exact selector, peer and port semantics'
  stock_traffic deny
}
normalize() { awk 'NF {$1=$1;print}' "$1"; }
check_14() {
  local dep file
  for dep in cert-manager cert-manager-webhook cert-manager-cainjector; do ready cert-manager "$dep"; done
  export_table > "$tmp/definitions.txt"
  [[ $(wc -l < "$tmp/definitions.txt") -ge 7 ]] || die 'Incomplete cert-manager CRDs on the cluster'
  k explain certificate.spec.subject --api-version=cert-manager.io/v1 > "$tmp/subject.txt"
  for file in definitions.txt subject.txt; do
    [[ -s lab14/$file ]] || die "Missing or empty lab14/$file"
    normalize "lab14/$file" > "$tmp/saved"
    normalize "$tmp/$file" > "$tmp/current"
    diff -q "$tmp/saved" "$tmp/current" || die "$file does not match current kubectl output"
    ok "$file matches current kubectl output"
  done
}
check_15() {
  need curl; need openssl
  local list url
  list=$(jp '{.data.nginx\.conf}' -n customs cm gate-config | awk '$1=="ssl_protocols" {$1=$1;print}')
  expect "$list" 'ssl_protocols TLSv1.3;' 'ConfigMap permits TLS 1.3 only'
  ready customs checkpoint
  cert customs
  forward customs checkpoint 443
  url="https://customs.harbor.test:$local_port/"
  local -a options=(--cacert "$tmp/lab.crt" --resolve "customs.harbor.test:$local_port:127.0.0.1")
  http_probe "$url" harbor-secure "${options[@]}" --tlsv1.3 --tls-max 1.3
  # Windows curl may return a generic Schannel error. Read the actual server alert.
  if openssl s_client -connect "127.0.0.1:$local_port" -servername customs.harbor.test \
      -tls1_2 -CAfile "$tmp/lab.crt" -verify_return_error </dev/null >"$tmp/tls" 2>&1; then
    die 'TLS 1.2 was accepted'
  else
    grep -Eiq 'alert protocol version|alert number 70|protocol.version.alert' "$tmp/tls" ||
      { cat "$tmp/tls" >&2; die 'Expected a TLS protocol alert, not an unrelated curl failure.'; }
    ok 'TLS 1.2 rejected specifically by protocol version'
  fi
}


