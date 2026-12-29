task() {
  cat <<'TASK'
- Review the three WordPress replicas in namespace relative-fawn. Split the node's available CPU and memory evenly between the three Pods, keeping headroom for the node.
- Give the init and application containers identical requests. Preserve their existing limits.
- You may scale to zero during editing. Finish with three Running, Ready Pods.
TASK
  if [[ -r $dir/budget ]]; then
    local node cpu memory
    read -r node cpu memory < "$dir/budget"
    echo "At setup, $node had ${cpu}m CPU and ${memory}Mi memory free for scheduling."
    echo 'The practice grader allows 5–40% headroom. Aim for about 20%.'
  fi
}
hints=(
  'Compare allocatable resources with requests already assigned to the selected node.'
  'Reserve overhead before dividing by three. A regular init container finishes before the application starts.'
)
home=relative-fawn
requires='A Kubernetes node with capacity for three WordPress Pods.'
# Convert Kubernetes quantities to millicores or MiB, including plain bytes.
quantity() {
  awk -v q="$1" -v resource="$2" 'BEGIN {
    if (q !~ /^[0-9]+([.][0-9]+)?[a-zA-Z]*$/) exit 1
    suffix=q; sub(/^[0-9.]+/,"",suffix)
    f[""]=1; f["m"]=0.001; f["u"]=0.000001; f["n"]=0.000000001
    f["Ki"]=1024; f["Mi"]=1048576; f["Gi"]=1073741824; f["Ti"]=1099511627776
    f["k"]=1000; f["M"]=1000000; f["G"]=1000000000
    if (!(suffix in f)) exit 1
    printf "%.0f\n",q*f[suffix]*(resource=="cpu" ? 1000 : 1/1048576)
  }'
}
prepare() {
  local node cpu memory cpu_used mem_used capacity
  # Prefer a worker over a control plane when both accept workloads.
  k get nodes -o 'go-template={{range .items}}{{if not .spec.unschedulable}}{{if not .spec.taints}}{{$rank := 0}}{{range $key,$v := .metadata.labels}}{{if eq $key "node-role.kubernetes.io/control-plane"}}{{$rank = 1}}{{end}}{{end}}{{$rank}} {{.metadata.name}} {{index .metadata.labels "kubernetes.io/hostname"}} {{.status.allocatable.cpu}} {{.status.allocatable.memory}} {{range .status.conditions}}{{if eq .type "Ready"}}{{.status}}{{end}}{{end}}{{"\n"}}{{end}}{{end}}{{end}}' | sort -k1,1 -k2,2r > "$tmp/nodes"
  local rank label state
  while read -r rank node label cpu memory state; do
    [[ $state == True && $label =~ ^[a-zA-Z0-9.-]+$ ]] || continue
    capacity=$(k describe node "$node" | awk '/^Allocated resources:/{a=1} a && $1=="cpu"{c=$2} a && $1=="memory"{print c,$2;a=0}')
    read -r cpu_used mem_used <<< "$capacity"
    [[ -n $cpu_used && -n $mem_used ]] || die 'Cannot read node resource requests.'
    cpu=$(( $(quantity "$cpu" cpu) - $(quantity "$cpu_used" cpu) ))
    memory=$(( $(quantity "$memory" memory) - $(quantity "$mem_used" memory) ))
    (( cpu >= 300 && memory >= 384 )) || continue
    printf '%s %s %s\n' "$node" "$cpu" "$memory" > "$dir/budget"
    render_starter "$label" "$cpu" "$memory" | k create -f -
    return
  done < "$tmp/nodes"
  die 'No ready schedulable node with sufficient free capacity.'
}
wait_starter() { rollout relative-fawn wordpress; }
render_starter() {
  [[ $1 =~ ^[a-zA-Z0-9.-]+$ && $2 =~ ^[0-9]+$ && $3 =~ ^[0-9]+$ ]] || die 'Invalid node budget.'
  start | sed "s/NODE_LABEL/$1/g;s/CPU_LIMIT/${2}m/g;s/MEM_LIMIT/${3}Mi/g"
}
reset_lab() {
  local node cpu memory label
  read -r node cpu memory < "$dir/budget"
  label=$(jp '{.metadata.labels.kubernetes\.io/hostname}' node "$node")
  render_starter "$label" "$cpu" "$memory" > "$tmp/start.yaml"
  k -n relative-fawn delete deployment wordpress --ignore-not-found
  awk '/^---/{show=1} show' "$tmp/start.yaml" | k create -f -
}
allocation() {
  local resource=$1 free=$2 app init value
  local base='.spec.template.spec'
  app=$(jp "{$base.containers[0].resources.requests.$resource}" -n "$home" deploy wordpress)
  init=$(jp "{$base.initContainers[0].resources.requests.$resource}" -n "$home" deploy wordpress)
  [[ -n $app && $init == "$app" ]] || die "Give both containers equal requests. App: ${app:-missing}, init: ${init:-missing}."
  value=$(quantity "$app" "$resource")
  (( value * 300 >= free * 60 && value * 300 <= free * 95 )) ||
    die "Found $app per Pod. Divide 60–95% of the available $free $3 equally across three Pods."
}
limits() {
  local group=$1 resource actual expected
  for resource in cpu memory; do
    actual=$(jp "{.spec.template.spec.$group[0].resources.limits.$resource}" -n "$home" deploy wordpress)
    if [[ $resource == cpu ]]; then expected=$cpu; else expected=$memory; fi
    expect "$(quantity "$actual" "$resource")" "$expected" "$resource limit"
  done
}
grade() {
  local node cpu memory
  read -r node cpu memory < "$dir/budget"
  item 'Equal, balanced CPU requests' allocation cpu "$cpu" millicores
  item 'Equal, balanced memory requests' allocation memory "$memory" MiB
  item 'Application limits unchanged' limits containers
  item 'Init limits unchanged' limits initContainers
  item 'Three ready replicas' ready relative-fawn wordpress 3
}
