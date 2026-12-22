# Q05 · Stream a cargo journal

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 5
```

## Assignment

- In *ledger*, Deployment *recorder* writes a line every two seconds to */var/log/cargo.log*.
- Add a *reader* container using *busybox:1.37* with */bin/sh -c 'tail -n+1 -f /var/log/cargo.log'*.
- Mount one shared *emptyDir* at */var/log*. Only add the mount to the writer. Prove that new entries reach stdout.

## Evidence

The checker compares the mounts, writer and reader, then samples the output twice. The timestamp must advance.

```bash
bash answer.sh 5
```

[Read the guided solution](solution.md) after your attempt.
