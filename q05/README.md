# Q05 · Stream a cargo journal

**Standalone lab** · Existing practice cluster. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q5 -o q5
bash q5 --q
bash q5 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- In *ledger*, Deployment *recorder* writes a line every two seconds to */var/log/cargo.log*.
- Add a *reader* container using *busybox:1.37* with */bin/sh -c 'tail -n+1 -f /var/log/cargo.log'*.
- Mount one shared *emptyDir* at */var/log*. Only add the mount to the writer. Prove that new entries reach stdout.

## Evidence

The checker compares the mounts, writer and reader, then samples the output twice. The timestamp must advance.

```bash
bash q5 --c
```

Read the worked solution with `bash q5 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 5` and `bash answer.sh 5` in the repository root. [Full-kit solution](solution.md)
