# Q08 · Make the visitor kiosk reachable

## Which of the three ports does a visitor use?

A declared *containerPort* documents a port. The process still needs to listen on it. The nodePort is a separate number exposed on the node.

Draw the node IP, Service and Pod in order. A Docker node address may be unreachable from the host. Use the supplied in-cluster probe to demonstrate the same NodePort path on desktop systems.

## Declare the listener port

The container is named kiosk. Only this entry changes. The following Service must target the same TCP port.

```yaml
spec:
  template:
    spec:
      containers:
      - name: kiosk
        ports:
        - containerPort: 80
          protocol: TCP
```

## Patch the named container and expose it

Inspect the patch first. The Service must match the Pod template labels. With this simple selector, expose can derive them from the Deployment.

```bash
kubectl -n lobby get deploy kiosk -o yaml
cat q08/patch.yaml
kubectl -n lobby patch deploy kiosk \
  --patch-file q08/patch.yaml
kubectl -n lobby expose deploy kiosk --name=kiosk-public \
  --type=NodePort --port=80 --target-port=80 --protocol=TCP
```

## Call the actual node port

Inspect the ready endpoints, then request the allocated port on the node’s InternalIP. The response should contain Welcome to nginx.

```bash
kubectl -n lobby rollout status deploy/kiosk
kubectl -n lobby get endpointslice
ip=$(kubectl get nodes -o jsonpath=\
'{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
port=$(kubectl -n lobby get svc kiosk-public \
  -o jsonpath='{.spec.ports[0].nodePort}')
kubectl -n lobby exec deploy/probe -- \
  wget -T 3 -qO- "http://$ip:$port/"
```

## Grade your attempt

The checker reads the assigned port and sends a request from the probe Pod through the node IP. It expects the nginx home page.

```bash
bash answer.sh 8

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/services-networking/service/#type-nodeport)
