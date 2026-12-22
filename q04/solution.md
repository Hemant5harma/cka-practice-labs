# Q04 · Budget three WordPress replicas

## Do init and app requests add together?

A regular init container finishes before the application starts. With one of each, the scheduler uses the *larger request per resource*, plus any applicable Pod overhead.

Ask what would change if prepare were a restartable sidecar. Here the budget is explicitly assigned to the workload so everyone gets the same answer on different machines. This lab tests scheduling and container readiness. It does not provision a WordPress database.

## Calculate the equal share

Subtract the single reserve once. Divide each result by three. Use the same pair for both sequential containers, then check that neither value exceeds the existing limit.

```text
                    CPU       Memory
Workload share      900m       960Mi
Reserve            -150m      -192Mi
Remaining           750m       768Mi
Per replica         250m       256Mi
```

## Read the two container entries

A strategic merge uses each container name to find the right entry. Setting only requests keeps the existing limits. Both entries receive the same calculated pair.

```yaml
spec:
  template:
    spec:
      containers:
      - name: bulletin
        resources:
          requests: {cpu: 250m, memory: 256Mi}
      initContainers:
      - name: prepare
        resources:
          requests: {cpu: 250m, memory: 256Mi}
```

## Change requests in both lists

Inspect the named entries in the strategic merge patch. It leaves limits intact. Apply the patch or make equivalent edits to both entries in the Pod template.

```bash
kubectl -n press get deploy bulletin -o yaml
cat q04/patch.yaml
kubectl -n press patch deploy bulletin \
  --type=strategic --patch-file q04/patch.yaml
```

## Confirm the rollout and both limits

Expect three updated and ready replicas. Check both the application and init blocks for 250m and 256Mi requests. The existing 600m and 512Mi limits must remain.

```bash
kubectl -n press rollout status deploy/bulletin
kubectl -n press get pods
kubectl -n press describe deploy bulletin
```

## Grade your attempt

The rollout must have three updated and ready replicas. Both request pairs and the unchanged limits must match.

```bash
bash answer.sh 4

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/workloads/pods/init-containers/)
- [Reference 2](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/)
