# Q11 · Reconnect MariaDB storage

## How do you select the existing volume?

Compare capacity, access modes and storage class. This lab provides a classless volume. Specify an empty storageClassName to prevent default provisioning.

## Bind the claim

The reference claim requests 250Mi and names the supplied volume. Check that it reaches Bound.

```bash
kubectl get pv
kubectl create -f lab11/answer.yaml
kubectl -n mariadb get pvc mariadb -o wide
```

## Edit the supplied Deployment

Replace the placeholder with the claim name and preserve the data mount. Apply that same file and wait for MariaDB initialization.

```bash
sed -i 's/claimName: FILL-ME/claimName: mariadb/' \
  ~/mariadb-deployment.yaml
kubectl apply -f ~/mariadb-deployment.yaml
kubectl -n mariadb rollout status deploy/mariadb
kubectl -n mariadb exec deploy/mariadb -- \
  healthcheck.sh --connect --innodb_initialized
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q11 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/storage/persistent-volumes/#reserving-a-persistentvolume)
