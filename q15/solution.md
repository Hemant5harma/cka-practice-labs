# Q15 · Enforce TLS 1.3 at customs

## Can a failed curl prove a security change?

A DNS error, connection refusal or trust failure can also break curl. *Check the negotiated version and the specific handshake alert* before claiming success.

Point out the subPath mount. Editing the ConfigMap alone leaves the existing container with its old file. Explain how a positive control rules out a dead server and why certificate verification is handled separately by the automated checker.

## Find the live TLS directive

Compare the mount and actual loaded configuration. The supplied server starts with both TLS 1.2 and TLS 1.3 allowed.

```bash
kubectl -n customs get deploy checkpoint -o yaml
kubectl -n customs get cm gate-config -o yaml
kubectl -n customs exec deploy/checkpoint -- nginx -T \
  2>&1 | grep ssl_protocols
```

## Replace just the protocol list

Edit the embedded configuration. Keep the existing server, certificate and paths. Restart to refresh the subPath mount. Check syntax and leave port forwarding running.

```bash
kubectl -n customs edit cm gate-config

# Inside nginx.conf, use this directive without the #
# ssl_protocols TLSv1.3;

kubectl -n customs rollout restart deploy/checkpoint
kubectl -n customs rollout status deploy/checkpoint
kubectl -n customs exec deploy/checkpoint -- nginx -t
kubectl -n customs port-forward svc/checkpoint 9443:443
```

## Force each TLS version separately

The first request should return harbor-secure. The second must fail with a protocol version alert. These diagnostic curls skip local self-signed certificate validation. The checker validates the certificate too.

```bash
host=customs.harbor.test
url="https://$host:9443/"
curl -kv --resolve "$host:9443:127.0.0.1" \
  --tlsv1.3 --tls-max 1.3 "$url"

curl -kv --resolve "$host:9443:127.0.0.1" \
  --tlsv1.2 --tls-max 1.2 "$url"
```

## Grade your attempt

The checker uses the lab certificate. TLS 1.3 must return the expected site and TLS 1.2 must fail specifically with a protocol alert.

```bash
bash answer.sh 15

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://nginx.org/en/docs/http/ngx_http_ssl_module.html#ssl_protocols)
- [Reference 2](https://curl.se/docs/manpage.html)
