# Q10 · Deploy Argo CD with existing CRDs

**Standalone lab** · Helm 3 and room for Argo CD. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q10 -o q10
bash q10 --q
bash q10 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- The *bridge* namespace is ready and Argo CD’s CRDs are preinstalled. Register the official chart repository as *argo*.
- Render chart *argo-cd 7.7.3* for release *captain* into *lab10/rendered.yaml*.
- Install that release with identical options. Neither the saved file nor the release should contain CRD definitions.

## Evidence

The checker compares the file and release inventories, verifies the chart and its values, checks the three existing CRDs and requires a ready server.

```bash
bash q10 --c
```

Read the worked solution with `bash q10 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 10` and `bash answer.sh 10` in the repository root. [Full-kit solution](solution.md)
