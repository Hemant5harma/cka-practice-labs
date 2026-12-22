# Q12 · Move the quay endpoint to Gateway API

## How do we know which controller answered?

A response from the old Ingress can conceal a broken migration. Target the *new controller’s Service* directly while preserving the original hostname and TLS server name.

Draw the old Traefik and new Envoy paths side by side. This local kind lab has no external load balancer. AddressNotAssigned may remain on the Gateway. We verify listener status and real TLS traffic through Envoy. A production migration would also require a reachable external address and DNS cutover.

## Read the original route first

Before changing anything, write down the host, Secret, path type and Service port. Confirm harbor-eg is accepted. The supplied lab has one HTTPS route.

```bash
kubectl -n quay get ingress dock -o yaml
kubectl get gatewayclass
kubectl -n quay get svc manifest
```

## Recreate the listener

The Gateway terminates TLS. Its listener references the existing Secret by name in the same namespace.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: breakwater, namespace: quay}
spec:
  gatewayClassName: harbor-eg
  listeners:
  - name: secure
    hostname: quay.harbor.test
    port: 443
    protocol: HTTPS
    tls:
      mode: Terminate
      certificateRefs: [{name: quay-tls}]
```

## Attach the route

The parent selects breakwater and its secure listener. The old Prefix path becomes PathPrefix. Forward to the Service port.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: cargo, namespace: quay}
spec:
  parentRefs: [{name: breakwater, sectionName: secure}]
  hostnames: [quay.harbor.test]
  rules:
  - matches:
    - path: {type: PathPrefix, value: /cargo}
    backendRefs:
    - {name: manifest, port: 8091}
```

## Target the Envoy data plane

Apply both objects. Confirm listener Programmed, route Accepted and ResolvedRefs. Once Envoy is ready, forward its Service directly. Local kind has no external load balancer.

```bash
kubectl apply -f lab12/answer.yaml
kubectl -n quay describe gateway breakwater
kubectl -n quay describe httproute cargo
label=gateway.envoyproxy.io/owning-gateway-name
svc=$(kubectl -n envoy-gateway-system get svc \
  -l "$label=breakwater" -o name)
kubectl -n envoy-gateway-system port-forward "$svc" 8443:443
```

## Check both sides of the cutover

Expect HTTP 200 and harbor-manifest. The first curl skips trust only for the local demo. The cutover command validates the certificate and body itself before deleting dock, then repeats the probe.

```bash
curl -ki --resolve quay.harbor.test:8443:127.0.0.1 \
  https://quay.harbor.test:8443/cargo

# Only after the expected response
bash lab.sh cutover 12
kubectl -n quay get ingress,gateway,httproute
```

## Grade your attempt

The checker validates the live listener, route and TLS certificate, requires the expected content through Envoy and confirms dock is gone.

```bash
bash answer.sh 12

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://gateway-api.sigs.k8s.io/guides/tls/)
- [Reference 2](https://gateway-api.sigs.k8s.io/api-types/httproute/)
- [Reference 3](https://gateway.envoyproxy.io/docs/tasks/quickstart/)
