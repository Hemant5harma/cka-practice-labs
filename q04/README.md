# Q04 · Budget three WordPress replicas

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 4
```

## Assignment

- The *press/bulletin* Deployment has three WordPress replicas and a regular init container. Their combined allocation is *900m CPU and 960Mi* for all three Pods.
- Reserve *150m CPU and 192Mi* across that budget. Split the rest equally among the Pods.
- Set identical requests on *prepare* and *bulletin*. Preserve limits and finish with *three ready replicas*.

## Evidence

The rollout must have three updated and ready replicas. Both request pairs and the unchanged limits must match.

```bash
bash answer.sh 4
```

[Read the guided solution](solution.md) after your attempt.
