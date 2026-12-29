# Q07 · Set the default StorageClass

## Why wait for a consumer?

WaitForFirstConsumer lets the scheduler consider Pod placement before binding local storage. A claim with no consumer can stay Pending.

## Inspect the current default

The provisioner is already running. Determine whether a previous class has a default annotation.

```bash
kubectl get storageclass
kubectl get storageclass -o yaml
```

## Configure local-path

Create the class with its explicit binding mode. For each previously marked default, clear that annotation. Leave Deployments and existing claims alone.

```bash
kubectl create -f q07/answer.yaml
while read -r old; do
  kubectl annotate storageclass "$old" --overwrite \
    storageclass.kubernetes.io/is-default-class=false
done < q07/defaults
kubectl get storageclass
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q7 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/storage/storage-classes/)
