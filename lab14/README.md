# Q14 · Prepare a cert-manager handover

**Standalone lab** · Permission to install cert-manager if absent. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q14 -o q14
bash q14 --q
bash q14 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- Verify the *cert-manager* controller, webhook and CA injector are ready.
- Save the default kubectl table for all main and ACME cert-manager CRDs, including its header, to *lab14/definitions.txt*. Use no output-format flag.
- Save the full help text for Certificate *spec.subject* to *lab14/subject.txt*.

## Evidence

The checker compares both files with fresh kubectl output, including the header and the ACME group. All three components must be ready.

```bash
bash q14 --c
```

Read the worked solution with `bash q14 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 14` and `bash answer.sh 14` in the repository root. [Full-kit solution](solution.md)
