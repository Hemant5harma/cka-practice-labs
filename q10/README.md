# Q10 · Deploy Argo CD with existing CRDs

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 10
```

## Assignment

- The *bridge* namespace is ready and Argo CD’s CRDs are preinstalled. Register the official chart repository as *argo*.
- Render chart *argo-cd 7.7.3* for release *captain* into *q10/rendered.yaml*.
- Install that release with identical options. Neither the saved file nor the release should contain CRD definitions.

## Evidence

The checker compares the file and release inventories, verifies the chart and its values, checks the three existing CRDs and requires a ready server.

```bash
bash answer.sh 10
```

[Read the guided solution](solution.md) after your attempt.
