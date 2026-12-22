# Q04 · Budget three WordPress replicas

**Standalone lab** · Cluster capacity for three WordPress replicas. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q4 -o q4
bash q4 --q
bash q4 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- The *press/bulletin* Deployment has three WordPress replicas and a regular init container. Their combined allocation is *900m CPU and 960Mi* for all three Pods.
- Reserve *150m CPU and 192Mi* across that budget. Split the rest equally among the Pods.
- Set identical requests on *prepare* and *bulletin*. Preserve limits and finish with *three ready replicas*.

## Evidence

The rollout must have three updated and ready replicas. Both request pairs and the unchanged limits must match.

```bash
bash q4 --c
```

Read the worked solution with `bash q4 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 4` and `bash answer.sh 4` in the repository root. [Full-kit solution](solution.md)
