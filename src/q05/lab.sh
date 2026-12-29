task() {
  cat <<'TASK'
- Work on Deployment synergy-leverager in the default namespace.
- Add a container named sidecar using busybox:stable. Run this command in it:
  /bin/sh -c 'tail -n+1 -f /var/log/synergy-leverager.log'
- Share /var/log between the two containers. The volume mount is the only change allowed to the existing container.
TASK
}
hints=(
  'Containers have separate filesystems. Find the directory both need to see.'
  'Use one emptyDir and mount it in both containers. Check logs with -c sidecar.'
)
home=default
shared=true
requires='A disposable Kubernetes cluster with kubectl.'
writer_spec() {
  gt '{{range .spec.template.spec.containers}}{{if eq .name "synergy-leverager"}}{{range $k,$v := .}}{{if ne $k "volumeMounts"}}{{printf "%s=%#v\n" $k $v}}{{end}}{{end}}{{end}}{{end}}' -n default deploy synergy-leverager
}
prepare() {
  absent -n default deploy synergy-leverager
  start | k create -f -
  writer_spec > "$dir/writer"
}
writer_unchanged() {
  writer_spec > "$tmp/writer"
  diff -u "$dir/writer" "$tmp/writer" || die 'Only add the /var/log mount to the existing container.'
  field /var/log '{.spec.template.spec.containers[?(@.name=="synergy-leverager")].volumeMounts[*].mountPath}' -n default deploy synergy-leverager
}
wait_starter() { rollout default synergy-leverager; }
reset_lab() { restore_deployment synergy-leverager; }
container_count() {
  local count
  count=$(gt '{{len .spec.template.spec.containers}}' -n default deploy synergy-leverager)
  expect "$count" 2
}
mounts() {
  local va vb
  va=$(jp '{.spec.template.spec.containers[?(@.name=="synergy-leverager")].volumeMounts[?(@.mountPath=="/var/log")].name}' -n default deploy synergy-leverager)
  vb=$(jp '{.spec.template.spec.containers[?(@.name=="sidecar")].volumeMounts[?(@.mountPath=="/var/log")].name}' -n default deploy synergy-leverager)
  [[ -n $va && $va == "$vb" ]] || die 'Both containers need the same mount at /var/log'

}
stream() {
  local pod log1 log2
  pod=$(gt '{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}} {{end}}{{end}}' -n default pods -l app=synergy-leverager)
  pod=${pod% }
  [[ -n $pod && $pod != *' '* ]] || die 'Waiting for exactly one current synergy-leverager Pod. Retry after rollout.'
  log1=$(k -n default logs "$pod" -c sidecar --tail=1)
  sleep 4
  log2=$(k -n default logs "$pod" -c sidecar --tail=1)
  [[ "$log2" =~ ^ship[[:space:]][0-9]+$ && "$log1" != "$log2" ]] || die 'Sidecar has no new timestamp. Check writer and mounts.'
  ok 'Log stream is advancing'
}
grade() {
  local commands='{.image}|{.command[*]}{range .args[*]}{" "}{@}{end}'
  item 'Deployment ready' ready default synergy-leverager 1
  item 'Exactly two containers' container_count
  item 'Writer preserved' writer_unchanged
  item 'Sidecar image and command' field 'busybox:stable|/bin/sh -c tail -n+1 -f /var/log/synergy-leverager.log' \
    "{range .spec.template.spec.containers[?(@.name==\"sidecar\")]}$commands{end}" -n default deploy synergy-leverager
  item 'Shared volume at /var/log' mounts
  item 'Sidecar logs advance' stream
}
