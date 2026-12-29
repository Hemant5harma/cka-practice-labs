task() {
  cat <<'TASK'
- Inspect Deployment frontend in namespace frontend and Deployment backend in namespace backend.
- Pick one NetworkPolicy from ~/netpol that permits only the required frontend-to-backend traffic.
- Apply one sample as supplied. Keep every original file intact.
TASK
}
hints=(
  'Compare how the from lists combine namespace and Pod selectors.'
  'Selectors in one peer must both match. Separate peers allow either source.'
)
backend_traffic() {
  local ip
  ip=$(pod_ip backend backend)
  probe frontend frontend "http://$ip:8080/" backend-ok
  probe frontend guest "http://$ip:8080/" backend-ok "$1"
  probe backend outsider "http://$ip:8080/" backend-ok "$1"
}
home=backend
requires='A cluster with NetworkPolicy enforcement, such as the completed Q6 cluster.'
notice='Prepare frontend and backend for policy testing'
prepare() {
  absent namespace frontend
  [[ ! -L $HOME/netpol ]] || die "Unexpected symlink at ~/netpol"
  mkdir -p "$HOME/netpol"
  local sample
  for sample in amber indigo jade; do "$sample" | supply "$HOME/netpol/$sample.yaml"; done
  start | k create -f -
  k -n frontend run guest --image=busybox:1.37 --restart=Never --labels=app=guest -- sleep 86400
  k -n backend run outsider --image=busybox:1.37 --restart=Never --labels=app=frontend -- sleep 86400
}
wait_starter() {
  local x
  for x in frontend/frontend backend/backend; do
    rollout "${x%/*}" "${x#*/}"
  done
  k -n frontend wait --for=condition=Ready pod/guest --timeout=300s
  k -n backend wait --for=condition=Ready pod/outsider --timeout=300s
  if [[ $owned == false || $action == reset ]]; then backend_traffic allow; fi
}
reset_lab() { k -n backend delete networkpolicy entry-amber entry-indigo entry-jade --ignore-not-found; }
samples() {
  local sample
  for sample in amber indigo jade; do
    "$sample" | cmp -s - "$HOME/netpol/$sample.yaml" || die "Restore the original $HOME/netpol/$sample.yaml."
  done
}
policy() {
  local spec expected
  field entry-indigo '{.items[*].metadata.name}' -n backend networkpolicy
  expected=$(indigo | k create -f - --dry-run=client -o 'jsonpath={.spec}')
  spec=$(jp '{.spec}' -n backend networkpolicy entry-indigo)
  expect "$spec" "$expected" 'Exact selector, peer and port semantics'
}
traffic() {
  local ip
  ip=$(pod_ip backend backend)
  probe "$1" "$2" "http://$ip:8080/" backend-ok "$3"
}
grade() {
  item 'Policy samples unchanged' samples
  item 'Single narrow ingress policy' policy
  item 'frontend/frontend allowed' traffic frontend frontend allow
  item 'frontend/guest blocked' traffic frontend guest deny
  item 'backend/outsider blocked' traffic backend outsider deny
}
