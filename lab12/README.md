# Q12 · Move the quay endpoint to Gateway API

**Standalone lab** · Helm 3, OpenSSL, curl and capacity for Traefik and Envoy. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q12 -o q12
bash q12 --q
bash q12 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- In *quay*, move Ingress *dock* to Gateway *breakwater* using class *harbor-eg* and HTTPS listener *secure*.
- Preserve *quay.harbor.test* on 443 with Secret *quay-tls*. Route the */cargo* prefix to *manifest:8091* through HTTPRoute *cargo*.
- Prove the new path works before retiring *dock*. Test again afterward.

## Evidence

The checker validates the live listener, route and TLS certificate, requires the expected content through Envoy and confirms dock is gone.

```bash
bash q12 --c
```

Read the worked solution with `bash q12 --so`. Use `bash q12 --cutover` to verify both sides of the migration. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 12` and `bash answer.sh 12` in the repository root. [Full-kit solution](solution.md)
