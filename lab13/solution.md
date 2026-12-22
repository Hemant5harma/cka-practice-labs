# Q13 · Restrict access to stock records

## When do two selectors mean AND?

In one peer, *both selectors must match*. A second dash starts a separate peer and permits another alternative. Policies are additive, so check for existing rules.

Before showing the solution, ask whether the namespace alone is enough. Compare a wrong label in the correct namespace with the same label in the wrong namespace. The setup runs all three probes before enforcement.

## Identify the two near misses

Read the labels on each source and the destination. Study the indentation under from in each sample. Require both source conditions in one peer and only the actual backend port.

```bash
kubectl get ns --show-labels
kubectl -n fleet get pods --show-labels
kubectl -n visitor get pods --show-labels
kubectl -n vault get deploy stock -o yaml
cat lab13/*.yaml
```

## Choose the single combined peer

Indigo selects stock, limits traffic to TCP 8080 and puts the namespace and Pod selectors in one source peer. Amber omits the source Pod label. Jade splits the alternatives.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: entry-indigo, namespace: vault}
spec:
  podSelector: {matchLabels: {app: stock}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: fleet
      podSelector: {matchLabels: {app: scanner}}
    ports: [{protocol: TCP, port: 8080}]
```

## Repeat the three probes

Wait for policy propagation. Expect harbor-stock from the approved scanner. The two controls should time out. A command error or missing Pod is inconclusive.

```bash
kubectl create -f lab13/indigo.yaml
ip=$(kubectl -n vault get pod -l app=stock \
  -o jsonpath='{.items[0].status.podIP}')
probe() {
  kubectl -n "$1" exec deploy/"$2" -- \
    wget -T 3 -qO- "http://$ip:8080/"
}
probe fleet scanner
probe fleet guest
probe visitor scanner
```

## Grade your attempt

The checker verifies the original sample files and active policy, then probes from three sources. Only fleet/scanner should reach the backend.

```bash
bash answer.sh 13

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
