# Q12 · Migrate web to Gateway API

## Which controller answered the request?

Setup gives the Ingress and Gateway separate Services. The lab hostname points to the new Gateway controller so a response from the original Ingress cannot mask a broken migration.

## Read the current Ingress

Note the hostname, TLS Secret, path type, backend name and Service port. Look up the installed GatewayClass.

```bash
kubectl -n default get ingress web -o yaml
kubectl get gatewayclass
kubectl -n default get svc manifest
```

## Connect the Gateway and route

The HTTPS listener terminates TLS on 443 using web-tls. The route attaches to web-gateway and preserves the root prefix and backend.

```bash
kubectl apply -f lab12/answer.yaml
kubectl -n default describe gateway web-gateway
kubectl -n default describe httproute web-route
```

## Prove HTTPS works before removal

On Killercoda with the hostname mapped, expect web-ok. The optional cutover helper independently verifies the certificate and response before removing web. It tests again afterward.

```bash
curl -k https://gateway.web.k8s.local
bash q12 cutover
kubectl -n default get ingress,gateway,httproute
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q12 check
```

## References

- [Reference 1](https://gateway-api.sigs.k8s.io/guides/tls/)
- [Reference 2](https://gateway-api.sigs.k8s.io/api-types/httproute/)
