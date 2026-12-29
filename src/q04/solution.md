# Q04 · Balance three WordPress replicas

## How much fits on the node?

The regular init container finishes before WordPress starts. With one of each the larger request determines the scheduling cost for each resource.

## Inspect the budget

Setup records unrequested CPU in millicores and memory in MiB before starting the workload. Compare that snapshot with the node’s allocatable resources and other requests.

```bash
read -r node cpu memory < q04/budget
kubectl describe node "$node"
kubectl -n relative-fawn get deploy wordpress -o yaml
```

## Reserve overhead and divide equally

This example leaves 20% unused. Divide the rest by three. The default container selector updates both the init and application containers. Check both lists and leave limits unchanged.

```bash
read -r node cpu memory < q04/budget
kubectl -n relative-fawn set resources deployment/wordpress \
  --requests="cpu=$((cpu*8/30))m,memory=$((memory*8/30))Mi"
```

## Verify three ready replicas

If you temporarily scaled to zero, scale back to three first. Compare the requests and limits on prepare and wordpress.

```bash
kubectl -n relative-fawn rollout status deploy/wordpress
kubectl -n relative-fawn get pods
kubectl -n relative-fawn describe deploy wordpress
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q4 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/workloads/pods/init-containers/)
- [Reference 2](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/)
