# Q13 · Choose the narrowest NetworkPolicy

## How do selectors combine?

A single peer with a namespace selector and Pod selector requires both to match. Separate peers are alternatives. Inspect the label and destination port before choosing a sample.

## Inspect both ends and all samples

The frontend Pod and namespace must both match. The backend container listens on TCP 8080. The Service port is a separate value.

```bash
kubectl -n frontend get deployment frontend -o yaml
kubectl -n backend get deployment backend -o yaml
kubectl get namespaces --show-labels
cat ~/netpol/*.yaml
```

## Apply the single matching sample

Indigo combines both selectors in one peer. Amber trusts a whole namespace. Jade allows alternative sources. Preserve all three files.

```bash
kubectl create -f ~/netpol/indigo.yaml
kubectl -n backend describe networkpolicy entry-indigo
```

## Compare traffic from three clients

The frontend request should succeed. The two control Pods should time out. Wait briefly for policy propagation.

```bash
ip=$(kubectl -n backend get pod -l app=backend \
  -o jsonpath='{.items[0].status.podIP}')
kubectl -n frontend exec deploy/frontend -- wget -T 3 -qO- "http://$ip:8080/"
kubectl -n frontend exec pod/guest -- wget -T 3 -qO- "http://$ip:8080/"
kubectl -n backend exec pod/outsider -- wget -T 3 -qO- "http://$ip:8080/"
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q13 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
