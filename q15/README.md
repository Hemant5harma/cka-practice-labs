# Q15 · Enforce TLS 1.3 at customs

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 15
```

## Assignment

- Deployment *customs/checkpoint* mounts a local NGINX configuration from ConfigMap *gate-config*.
- Update that ConfigMap to allow *TLS 1.3 only* and load the change into the running server.
- At *customs.harbor.test*, prove that TLS 1.3 returns *harbor-secure* and TLS 1.2 fails during the handshake.

## Evidence

The checker uses the lab certificate. TLS 1.3 must return the expected site and TLS 1.2 must fail specifically with a protocol alert.

```bash
bash answer.sh 15
```

[Read the guided solution](solution.md) after your attempt.
