# Q14 · Prepare a cert-manager handover

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 14
```

## Assignment

- Verify the *cert-manager* controller, webhook and CA injector are ready.
- Save the default kubectl table for all main and ACME cert-manager CRDs, including its header, to *q14/definitions.txt*. Use no output-format flag.
- Save the full help text for Certificate *spec.subject* to *q14/subject.txt*.

## Evidence

The checker compares both files with fresh kubectl output, including the header and the ACME group. All three components must be ready.

```bash
bash answer.sh 14
```

[Read the guided solution](solution.md) after your attempt.
