# Q12 · Move the quay endpoint to Gateway API

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 12
```

## Assignment

- In *quay*, move Ingress *dock* to Gateway *breakwater* using class *harbor-eg* and HTTPS listener *secure*.
- Preserve *quay.harbor.test* on 443 with Secret *quay-tls*. Route the */cargo* prefix to *manifest:8091* through HTTPRoute *cargo*.
- Prove the new path works before retiring *dock*. Test again afterward.

## Evidence

The checker validates the live listener, route and TLS certificate, requires the expected content through Envoy and confirms dock is gone.

```bash
bash answer.sh 12
```

[Read the guided solution](solution.md) after your attempt.
