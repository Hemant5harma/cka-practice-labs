# Q06 · Bring a new cluster online

## How do we distinguish connectivity from enforcement?

Standalone Flannel supplies connectivity. *Calico* also enforces NetworkPolicy. Installing a controller alone leaves out the instruction telling it what to create.

Use only the empty network cluster. Pending Pods are expected while the network components start. Once the checks pass you can use this cluster for Q13.

## Confirm the cluster has no CNI

Verify the context and the cluster configuration. Confirm there is no other active CNI. Prepare the test workloads with setup before installing anything.

```bash
kubectl config current-context
cat q06/cluster.yaml
kubectl get nodes
kubectl -n kube-system get ds
```

## Install the three versioned manifests

The definitions register types. The operator watches them. The final file requests installation. Check that its pool matches the configured subnet. Stop on an error and allow time for image pulls.

```bash
base=https://raw.githubusercontent.com/projectcalico/calico
base="$base/v3.32.0/manifests"
kubectl create -f "$base/operator-crds.yaml"
kubectl wait --for=condition=Established \
  crd/installations.operator.tigera.io
kubectl create -f "$base/tigera-operator.yaml"
kubectl -n tigera-operator rollout status deploy/tigera-operator
kubectl create -f "$base/custom-resources.yaml"
kubectl get tigerastatus
```

## Run the same request three times

Wait until both test Pods in default are Ready. The first and last requests should show nginx. Give policy changes a moment to propagate. The middle request must time out. Remove only the test rule before running the checker.

```bash
kubectl -n default get pods -o wide
ip=$(kubectl -n default get pod -l app=cka-server \
  -o jsonpath='{.items[0].status.podIP}')
probe() {
  kubectl -n default exec deploy/probe -- \
    wget -T 3 -qO- "http://$ip"
}
probe
kubectl create -f q06/block.yaml
sleep 3
probe
kubectl delete -f q06/block.yaml
sleep 3
probe
```

## Grade your attempt

The checker confirms the Calico version and readiness. It adds a temporary deny rule in default, removes it and tests the same address again.

```bash
bash q6 check
```

## References

- [Reference 1](https://raw.githubusercontent.com/projectcalico/calico/v3.32.0/manifests/operator-crds.yaml)
- [Reference 2](https://raw.githubusercontent.com/projectcalico/calico/v3.32.0/manifests/tigera-operator.yaml)
- [Reference 3](https://raw.githubusercontent.com/projectcalico/calico/v3.32.0/manifests/custom-resources.yaml)
