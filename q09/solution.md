# Q09 · Give the courier scheduling priority

## Which priorities count in a user workload ranking?

Exclude the Kubernetes system classes. Within the remaining set, *find the maximum first, then subtract one*. A healthy cluster may schedule the Pod without any eviction.

Ask viewers to ignore system classes before reading the maximum. Explain why manually scaling down a neighbor bypasses the learning objective. No eviction is required to pass.

## Calculate the priority from this lab

The provided user values are 310 and 820. Confirm them before computing the new value. Ignore the much larger built-in priorities.

```bash
kubectl get priorityclass --sort-by=.value
kubectl -n dispatch get deploy
echo $((820 - 1))
```

## Put the reference on the Pod template

The class name goes inside spec.template.spec. The next rollout creates Pods with the new priority.

```yaml
spec:
  template:
    spec:
      priorityClassName: harbor-expedite
```

## Roll the new class into courier

Set the cluster-wide class separately from the namespaced Deployment. The default preemption policy allows lower-priority victims. Changing the template replaces the Pods.

```bash
kubectl create priorityclass harbor-expedite \
  --value=819 --global-default=false
kubectl -n dispatch patch deploy courier \
  --patch-file q09/patch.yaml
```

## Verify the new Pod and its neighbor

Confirm 819, the policy and the class on the running courier Pod. The board Deployment should remain at its initial generation.

```bash
kubectl get priorityclass harbor-expedite -o yaml
kubectl -n dispatch rollout status deploy/courier
kubectl -n dispatch get pods \
  -o custom-columns=NAME:.metadata.name,PC:.spec.priorityClassName
kubectl -n dispatch get deploy board \
  -o jsonpath='{.metadata.generation}'
```

## Grade your attempt

The checker recalculates the highest eligible priority, checks preemption and verifies that courier rolled out without changing board.

```bash
bash answer.sh 9

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/)
