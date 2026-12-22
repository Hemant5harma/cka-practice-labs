# Q13 · Restrict access to stock records

**Standalone lab** · A CNI that enforces NetworkPolicy, such as the Q6 cluster. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q13 -o q13
bash q13 --q
bash q13 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- Only *fleet/scanner* may reach *vault/stock* on *TCP 8080*.
- Inspect the three YAML samples in *lab13*. Apply exactly one unchanged sample. Preserve all three files.
- Prove that *fleet/guest* and *visitor/scanner* both lose access.

## Evidence

The checker verifies the original sample files and active policy, then probes from three sources. Only fleet/scanner should reach the backend.

```bash
bash q13 --c
```

Read the worked solution with `bash q13 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 13` and `bash answer.sh 13` in the repository root. [Full-kit solution](solution.md)
