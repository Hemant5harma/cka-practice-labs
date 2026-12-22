# Q11 · Reconnect the archive database

## How do we reuse a disk in a cluster with a default class?

Use *volumeName* to select the retained PV. Give the PVC an explicit empty storage class for a classless PV. Omitting the field could select the default class.

Show why 512Mi fits on a 1Gi PV. Distinguish the Bound state from a working database. Point out that the lab uses a single-node hostPath. This is a teaching environment and contains no production data.

## Trace the volume and mount names

Confirm the PV is Available with the correct access mode. Locate the incomplete claimName in the starter. The supplied Secret provides a generated database password.

```bash
kubectl get pv archive-disk -o yaml
cat lab11/starter.yaml
```

## Select the retained volume

Keep storageClassName explicitly empty. Binding by name still requires sufficient capacity, a compatible mode and an available volume.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: records
  namespace: archive
spec:
  volumeName: archive-disk
  storageClassName: ''
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 512Mi
```

## Connect the existing data mount

Compare the supplied answer with the starter. The second document uses claimName records under volume files. Preserve the data path and the existing readiness probe.

```bash
grep -A 4 'volumes:' lab11/answer.yaml
kubectl apply -f lab11/answer.yaml
kubectl -n archive rollout status deploy/catalog
```

## Check the disk and the database

The claim must say Bound and show archive-disk. Inspect the mount in the new Pod, then run the image’s health check. Expect exit code zero.

```bash
kubectl -n archive get pvc records
kubectl -n archive describe deploy catalog
kubectl -n archive exec deploy/catalog -- \
  healthcheck.sh --connect --innodb_initialized
echo $?
```

## Grade your attempt

The checker follows the bound claim to the data path and runs the MariaDB health check inside the container.

```bash
bash answer.sh 11

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#reserving-a-persistentvolume)
