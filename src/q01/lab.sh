task() {
  cat <<'TASK'
- Create HorizontalPodAutoscaler apache-server for Deployment apache-server in namespace autoscale.
- Keep 1–4 replicas and target 50% average CPU utilization.
- Give downscaling a 30-second stabilization window to smooth short dips.
TASK
}
hints=(
  'Inspect the CPU request and the metrics available in autoscale.'
  'Use autoscaling/v2. Explore kubectl explain hpa.spec.behavior.scaleDown.'
)
home=autoscale
requires='Kubernetes with the autoscaling/v2 API.'
prepare() { start | k create -f -; }
wait_starter() { rollout autoscale apache-server; }
reset_lab() {
  local owner
  field q1 '{.metadata.labels.cka-lab}' namespace autoscale
  owner=$(gt '{{.metadata.name}}/{{index .metadata.labels "cka-lab"}}' -n autoscale deploy apache-server --ignore-not-found)
  [[ -z $owner || $owner == apache-server/q1 ]] || die 'Refusing to replace a workload without the Q1 label.'
  k -n autoscale delete hpa apache-server --ignore-not-found
  restore_deployment apache-server
}
hpa_row() {
  local fmt='{{.metadata.name}}|{{with .spec}}{{.scaleTargetRef.apiVersion}}/{{.scaleTargetRef.kind}}/{{.scaleTargetRef.name}}|{{.minReplicas}}|{{.maxReplicas}}|{{range .metrics}}{{.type}}/{{with .resource}}{{.name}}/{{.target.type}}/{{.target.averageUtilization}}%{{end}}{{end}}|{{with .behavior}}{{with .scaleDown}}{{.stabilizationWindowSeconds}}{{end}}{{end}}{{end}}|{{with .status}}{{range .conditions}}{{if eq .type "ScalingActive"}}{{.status}}{{end}}{{end}}/{{range .currentMetrics}}{{with .resource}}{{if eq .name "cpu"}}{{.current.averageUtilization}}{{end}}{{end}}{{end}}{{end}}'
  k -n autoscale get hpa apache-server --ignore-not-found -o "go-template=$fmt"
}
grade() {
  local row name target low high metric window cpu
  row=$(hpa_row)
  IFS='|' read -r name target low high metric window cpu <<< "$row"
  item 'HPA in autoscale' expect "$name" apache-server
  item 'Scale target' expect "$target" apps/v1/Deployment/apache-server
  item 'Minimum replicas' expect "$low" 1
  item 'Maximum replicas' expect "$high" 4
  if [[ $metric == Resource/cpu/Utilization/* ]]; then
    item 'CPU utilization' expect "${metric#Resource/cpu/Utilization/}" 50%
  else
    item 'CPU metric' expect "$metric" Resource/cpu/Utilization/50%
  fi
  item 'Downscale window (seconds)' expect "$window" 30
  if [[ -n $name && ! $cpu =~ ^True/[0-9]+$ ]]; then
    echo 'Info: CPU samples are unavailable. The configuration can still be graded.'
  fi
}
