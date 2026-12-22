# Q11 · Reconnect the archive database

**Standalone lab** · Disposable database node and permission to create a hostPath PV. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q11 -o q11
bash q11 --q
bash q11 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- The archive team has a retained volume named *archive-disk*. Use it for MariaDB in *archive*.
- Request *512Mi* with *ReadWriteOnce* in PVC *records*. Keep the existing classless PV.
- Complete the *catalog* Deployment from the starter so */var/lib/mysql* uses that claim. Verify database readiness.

## Evidence

The checker follows the bound claim to the data path and runs the MariaDB health check inside the container.

```bash
bash q11 --c
```

Read the worked solution with `bash q11 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 11` and `bash answer.sh 11` in the repository root. [Full-kit solution](solution.md)
