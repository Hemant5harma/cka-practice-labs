# Q07 · Change the default storage class

## Why wait for a consumer?

A local volume on node A cannot follow a Pod to node B. *WaitForFirstConsumer* lets placement constraints inform provisioning or binding before the storage location is fixed.

Use two hypothetical nodes to explain the problem, then return to the single-node demo. Ask when an unused Pending claim is normal. Explain why having two defaults makes a transition harder to reason about.

## Find the existing default

Identify the current default annotation and verify the provisioner is running. This exercise assumes the standard class on a clean kind cluster.

```bash
kubectl get storageclass
kubectl get sc standard -o yaml
kubectl -n local-path-storage get deploy
```

## Declare the binding mode explicitly

Use a string for the default annotation. The mode matters independently of which class is the default.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: dock-local
  annotations:
    storageclass.kubernetes.io/is-default-class: 'true'
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Delete
```

## Complete the switch and inspect both classes

Create the new class before demoting the old one. Expect one default marker beside dock-local, both classes present and the exact delayed binding mode.

```bash
kubectl create -f q07/answer.yaml
kubectl annotate sc standard --overwrite \
  storageclass.kubernetes.io/is-default-class=false
kubectl get sc
kubectl describe sc dock-local
```

## Grade your attempt

The checker requires exactly one default, the right binding mode, the original standard class and a ready provisioner.

```bash
bash answer.sh 7

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/storage/storage-classes/)
