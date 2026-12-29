task() {
  cat <<'TASK'
- Find the greatest priority among the existing user-defined classes. Create high-priority one point below it.
- Assign it to Deployment busybox-logger in namespace priority and verify the rollout.
- Let the scheduler preempt lower-priority Pods if capacity is short. Leave every other Deployment in priority untouched.
TASK
}
hints=(
  'Exclude system priorities when you sort the numeric values.'
  'Set priorityClassName on the Pod template. Check the rollout and compare other-app.'
)
highest_priority() {
  jp '{range .items[*]}{.metadata.name}{" "}{.value}{"\n"}{end}' priorityclass |
    awk '$1 !~ /^system-/ && $1!="high-priority" {if (!seen || $2>m) m=$2; seen=1} END {print seen ? m : 0}'
}
home=priority
requires='A disposable cluster with permission to create PriorityClasses.'
notice='Create two lab PriorityClasses'
prepare() {
  local name
  for name in routine urgent high-priority; do absent priorityclass "$name"; done
  start | k create -f -
  highest_priority > "$dir/maximum"
  other_deployments > "$dir/others"
}
other_deployments() {
  gt '{{range .items}}{{if ne .metadata.name "busybox-logger"}}{{.metadata.name}} {{.metadata.uid}} {{.metadata.generation}}{{"\n"}}{{end}}{{end}}' -n priority deploy | sort
}
unchanged() {
  other_deployments > "$tmp/others"
  diff -u "$dir/others" "$tmp/others" || die 'The other Deployments must stay unchanged. Pod evictions are allowed.'
}
wait_starter() { rollout priority busybox-logger; rollout priority other-app; }
reset_lab() {
  restore_deployment busybox-logger
  k delete priorityclass high-priority --ignore-not-found
}
priority_value() {
  local base
  base=$(<"$dir/maximum")
  field "$((base-1))" '{.value}' priorityclass high-priority
}
grade() {
  item 'Priority value' priority_value
  item 'Preemption policy' field PreemptLowerPriority '{.preemptionPolicy}' priorityclass high-priority
  item 'Logger ready' ready priority busybox-logger 1
  item 'Priority on busybox-logger' field high-priority '{.spec.template.spec.priorityClassName}' -n priority deploy busybox-logger
  item 'Other Deployments unchanged' unchanged
}
