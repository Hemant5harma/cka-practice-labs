# Q05 · Stream a cargo journal

## Does a matching path mean a shared file?

Containers have independent writable layers. A shared *emptyDir* survives a container restart but disappears when its Pod goes away.

Ask why a matching path inside a second container is insufficient. Point out the volume name on both mounts. If the reader starts before the file exists, inspect restarts. A snapshot of old lines alone cannot prove that the reader follows new writes.

## Locate the writer’s file

Find the command, destination path and original image. A new mount hides any image content at the mount point, so check the existing directory first.

```bash
kubectl -n ledger get deploy recorder -o yaml
kubectl -n ledger exec deploy/recorder -- \
  tail /var/log/cargo.log
```

## Follow the journal mount

The two mount entries reference the same journal volume. This is the relevant part of the Pod spec. The full patch wraps it in spec.template.spec.

```yaml
volumes:
- {name: journal, emptyDir: {}}
containers:
- name: recorder
  volumeMounts:
  - {name: journal, mountPath: /var/log}
- name: reader
  image: busybox:1.37
  command:
  - /bin/sh
  - -c
  - tail -n+1 -f /var/log/cargo.log
  volumeMounts:
  - {name: journal, mountPath: /var/log}
```

## Attach the same volume twice

Read the patch. The reader starts from line one and follows the file. The writer keeps its original command and receives just one mount.

```bash
cat q05/patch.yaml
kubectl -n ledger patch deploy recorder \
  --type=strategic --patch-file q05/patch.yaml
kubectl -n ledger rollout status deploy/recorder
```

## Look for a changing timestamp

Compare the file and the reader logs on the single replica. Wait for a new ship record. A static first line does not prove the stream works.

```bash
pod=$(kubectl -n ledger get pod -l app=recorder \
  -o go-template='{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}}{{end}}{{end}}')
kubectl -n ledger exec "$pod" -c recorder -- \
  tail -n 2 /var/log/cargo.log
kubectl -n ledger logs "$pod" -c reader --tail=2
sleep 4
kubectl -n ledger logs "$pod" -c reader --tail=2
```

## Grade your attempt

The checker compares the mounts, writer and reader, then samples the output twice. The timestamp must advance.

```bash
bash answer.sh 5

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/storage/volumes/#emptydir)
