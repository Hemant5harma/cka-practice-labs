# Q07 · Change the default storage class

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 7
```

## Assignment

- The port’s single-node lab already uses *rancher.io/local-path*. Create StorageClass *dock-local* for that provisioner.
- Select *WaitForFirstConsumer* and make the new class the only default.
- Retain *standard* as a non-default class. Leave Pods, Deployments and PVCs unchanged.

## Evidence

The checker requires exactly one default, the right binding mode, the original standard class and a ready provisioner.

```bash
bash answer.sh 7
```

[Read the guided solution](solution.md) after your attempt.
