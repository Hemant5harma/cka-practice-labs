# Q02 · Route requests to the echo service

## Which port belongs in an Ingress?

The backend references a Service by name and Service port. The Ingress controller matches the request host and path before forwarding traffic.

## Inspect the controller and backend

Look up the installed IngressClass and the port advertised by the Service.

```bash
kubectl get ingressclass
kubectl -n sound-repeater get svc echoserver-service
kubectl -n sound-repeater get endpointslice
```

## Define the rule

Traefik handles the lab Ingress. The star in the kubectl rule creates a Prefix match.

```bash
kubectl -n sound-repeater create ingress echo --class=traefik \
  --rule='example.org/echo*=echoserver-service:8080'
kubectl -n sound-repeater describe ingress echo
```

## Verify the HTTP response

On the playground node, target the lab controller directly to avoid public DNS. Expect HTTP 200 from the echo backend. With the hosts mapping, curl -i http://example.org/echo works too.

```bash
ip=$(kubectl -n kube-system get svc cka-ingress \
  -o jsonpath='{.spec.clusterIP}')
curl -i --resolve "example.org:80:$ip" http://example.org/echo
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q2 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [Reference 2](https://doc.traefik.io/traefik/providers/kubernetes-ingress/)
