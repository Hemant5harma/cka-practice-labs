# Q13 · Restrict access to stock records

**Environment**   kind-harbor-net

Complete Q06 on the network cluster first.

Run once from the repository root.

```bash
bash setup.sh 13
```

## Assignment

- Only *fleet/scanner* may reach *vault/stock* on *TCP 8080*.
- Inspect the three YAML samples in *q13*. Apply exactly one unchanged sample. Preserve all three files.
- Prove that *fleet/guest* and *visitor/scanner* both lose access.

## Evidence

The checker verifies the original sample files and active policy, then probes from three sources. Only fleet/scanner should reach the backend.

```bash
bash answer.sh 13
```

[Read the guided solution](solution.md) after your attempt.
