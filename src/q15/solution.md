# Q15 · Require TLS 1.3 in NGINX

## What proves that TLS 1.2 is disabled?

A certificate or DNS error can also cause a failed request. Check TLS 1.3 first, then confirm a protocol-version alert from the TLS 1.2 client.

## Edit the protocol list

In nginx.conf inside the ConfigMap, set the directive to ssl_protocols TLSv1.3; and preserve the remaining configuration. A subPath mount needs a fresh Pod.

```bash
kubectl -n nginx-static edit configmap nginx-config
kubectl -n nginx-static rollout restart deployment/nginx-static
kubectl -n nginx-static rollout status deployment/nginx-static
kubectl -n nginx-static exec deploy/nginx-static -- nginx -t
```

## Test the endpoint

With the hosts mapping enabled, the first command should return tls-ok. The second should fail at protocol negotiation. The checker validates the lab certificate separately.

```bash
curl -k --tlsv1.3 https://web.k8s.local
curl --tls-max 1.2 https://web.k8s.local
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q15 check
```

## References

- [Reference 1](https://nginx.org/en/docs/http/ngx_http_ssl_module.html#ssl_protocols)
- [Reference 2](https://curl.se/docs/manpage.html)
