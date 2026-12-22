# Q02 · Publish the radar health endpoint

**Standalone lab** · Helm 3 and curl for Traefik. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q2 -o q2
bash q2 --q
bash q2 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- The operations team needs the address *http://radar.harbor.test/status*.
- In *radar*, create Ingress *signal* with class *traefik* and a *Prefix* match to Service *beacon* on port *8090*.
- Confirm *HTTP 200* with the text *harbor-beacon*.

## Evidence

The checker verifies the rule and makes a real HTTP request through Traefik. A matching status with the wrong backend text fails.

```bash
bash q2 --c
```

Read the worked solution with `bash q2 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 2` and `bash answer.sh 2` in the repository root. [Full-kit solution](solution.md)
