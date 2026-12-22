# Q15 · Enforce TLS 1.3 at customs

**Standalone lab** · OpenSSL and TLS 1.3 capable curl. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q15 -o q15
bash q15 --q
bash q15 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- Deployment *customs/checkpoint* mounts a local NGINX configuration from ConfigMap *gate-config*.
- Update that ConfigMap to allow *TLS 1.3 only* and load the change into the running server.
- At *customs.harbor.test*, prove that TLS 1.3 returns *harbor-secure* and TLS 1.2 fails during the handshake.

## Evidence

The checker uses the lab certificate. TLS 1.3 must return the expected site and TLS 1.2 must fail specifically with a protocol alert.

```bash
bash q15 --c
```

Read the worked solution with `bash q15 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 15` and `bash answer.sh 15` in the repository root. [Full-kit solution](solution.md)
