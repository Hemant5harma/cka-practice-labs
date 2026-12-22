# Q09 · Give the courier scheduling priority

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 9
```

## Assignment

- Dispatch needs *harbor-expedite* with a value immediately below the highest existing user-defined PriorityClass.
- Keep the class non-default and permit *PreemptLowerPriority*. Roll it out to *dispatch/courier*.
- Confirm a healthy rollout. Preserve the existing *dispatch/board* Deployment.

## Evidence

The checker recalculates the highest eligible priority, checks preemption and verifies that courier rolled out without changing board.

```bash
bash answer.sh 9
```

[Read the guided solution](solution.md) after your attempt.
