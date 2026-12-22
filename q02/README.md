# Q02 · Publish the radar health endpoint

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 2
```

## Assignment

- The operations team needs the address *http://radar.harbor.test/status*.
- In *radar*, create Ingress *signal* with class *traefik* and a *Prefix* match to Service *beacon* on port *8090*.
- Confirm *HTTP 200* with the text *harbor-beacon*.

## Evidence

The checker verifies the rule and makes a real HTTP request through Traefik. A matching status with the wrong backend text fails.

```bash
bash answer.sh 2
```

[Read the guided solution](solution.md) after your attempt.
