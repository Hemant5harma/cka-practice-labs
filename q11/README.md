# Q11 · Reconnect the archive database

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 11
```

## Assignment

- The archive team has a retained volume named *archive-disk*. Use it for MariaDB in *archive*.
- Request *512Mi* with *ReadWriteOnce* in PVC *records*. Keep the existing classless PV.
- Complete the *catalog* Deployment from the starter so */var/lib/mysql* uses that claim. Verify database readiness.

## Evidence

The checker follows the bound claim to the data path and runs the MariaDB health check inside the container.

```bash
bash answer.sh 11
```

[Read the guided solution](solution.md) after your attempt.
