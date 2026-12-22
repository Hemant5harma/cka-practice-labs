# Q07 · Change the default storage class

**Standalone lab** · Fresh kind cluster with the standard local-path class. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q7 -o q7
bash q7 --q
bash q7 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- The port’s single-node lab already uses *rancher.io/local-path*. Create StorageClass *dock-local* for that provisioner.
- Select *WaitForFirstConsumer* and make the new class the only default.
- Retain *standard* as a non-default class. Leave Pods, Deployments and PVCs unchanged.

## Evidence

The checker requires exactly one default, the right binding mode, the original standard class and a ready provisioner.

```bash
bash q7 --c
```

Read the worked solution with `bash q7 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 7` and `bash answer.sh 7` in the repository root. [Full-kit solution](solution.md)
