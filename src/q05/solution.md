# Q05 · Stream a shared application log

## Does a matching path mean a shared file?

Containers have independent writable layers. A shared *emptyDir* survives a container restart but disappears when its Pod goes away.

Both mounts must use the same volume name. If the sidecar starts before the file exists, inspect restarts. Look for new timestamps to confirm the sidecar follows writes.

## Locate the writer’s file

Find the command, destination path and original image. A new mount hides any image content at the mount point, so check the existing directory first.

```bash
kubectl -n default get deploy synergy-leverager -o yaml
kubectl -n default exec deploy/synergy-leverager -- \
  tail /var/log/synergy-leverager.log
```

## Attach the same volume twice

Read the patch. The sidecar starts from line one and follows the file. The writer keeps its original command and receives just one mount.

```bash
cat q05/patch.yaml
kubectl -n default patch deploy synergy-leverager \
  --type=strategic --patch-file q05/patch.yaml
kubectl -n default rollout status deploy/synergy-leverager
```

## Look for a changing timestamp

Compare the file and the sidecar logs on the single replica. Wait for a new ship record. A static first line does not prove the stream works.

```bash
kubectl -n default exec deploy/synergy-leverager -c synergy-leverager -- \
  tail -n 2 /var/log/synergy-leverager.log
kubectl -n default logs deploy/synergy-leverager -c sidecar --tail=2
sleep 4
kubectl -n default logs deploy/synergy-leverager -c sidecar --tail=2
```

## Grade your attempt

The checker compares the mounts, writer and sidecar, then samples the output twice. The timestamp must advance.

```bash
bash q5 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/storage/volumes/#emptydir)
