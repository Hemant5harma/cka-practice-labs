# Q09 · Set priority and allow preemption

## Which priorities count?

Exclude the system classes when ranking user workloads. The scheduler may preempt lower-priority Pods when there is pressure. A successful rollout on an idle node may need no eviction.

## Calculate the new value

Inspect the classes before creating high-priority. Subtract one from the largest user-defined value.

```bash
kubectl get priorityclass --sort-by=.value
highest=$(kubectl get priorityclass --no-headers | \
  awk '$1 !~ /^system-/ && $1!="high-priority" {print $2}' | \
  sort -n | tail -1)
kubectl create priorityclass high-priority \
  --value="$((highest-1))" --global-default=false
```

## Patch the Pod template

Use the default PreemptLowerPriority policy. Only patch busybox-logger. Let the scheduler manage competing Pods.

```bash
kubectl -n priority patch deploy busybox-logger \
  --patch-file q09/patch.yaml
kubectl -n priority rollout status deploy/busybox-logger
kubectl -n priority get pods
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q9 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/)
