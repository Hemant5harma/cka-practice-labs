# Q09 · Give the courier scheduling priority

**Standalone lab** · Access to create PriorityClasses. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q9 -o q9
bash q9 --q
bash q9 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- Dispatch needs *harbor-expedite* with a value immediately below the highest existing user-defined PriorityClass.
- Keep the class non-default and permit *PreemptLowerPriority*. Roll it out to *dispatch/courier*.
- Confirm a healthy rollout. Preserve the existing *dispatch/board* Deployment.

## Evidence

The checker recalculates the highest eligible priority, checks preemption and verifies that courier rolled out without changing board.

```bash
bash q9 --c
```

Read the worked solution with `bash q9 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 9` and `bash answer.sh 9` in the repository root. [Full-kit solution](solution.md)
