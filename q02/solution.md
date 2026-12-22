# Q02 · Publish the radar health endpoint

## Which port does the Ingress rule need?

A routing rule identifies a Service by name and *Service port*. The client-facing port and the Pod’s listening port can both differ from that value.

Trace three values on screen. Port 80 accepts HTTP, 8090 names the Service port, and 8080 is the container listener. Use the marker in the response to show which backend actually answered.

## Compare the two backend ports

Read port and targetPort. Check that the controller class exists and the Service selector finds a ready endpoint.

```bash
kubectl get ingressclass
kubectl -n radar get svc beacon -o yaml
kubectl -n radar get endpointslice
```

## Generate the Prefix match

The final asterisk tells kubectl to create a Prefix path. Inspect the resulting rule. The kit also includes the equivalent answer.yaml.

```bash
kubectl -n radar create ingress signal --class=traefik \
  --rule='radar.harbor.test/status*=beacon:8090'
kubectl -n radar describe ingress signal
```

## Send a request through Traefik

Keep the forwarding process open. Send the intended Host header from a second terminal. Check the HTTP status and the response body. A generic 200 from another service would be misleading.

```bash
# Terminal A
kubectl -n harbor-edge port-forward svc/traefik 8080:80

# Terminal B
curl -i -H 'Host: radar.harbor.test' \
  http://127.0.0.1:8080/status
```

## Grade your attempt

The checker verifies the rule and makes a real HTTP request through Traefik. A matching status with the wrong backend text fails.

```bash
bash answer.sh 2

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [Reference 2](https://doc.traefik.io/traefik/providers/kubernetes-ingress/)
