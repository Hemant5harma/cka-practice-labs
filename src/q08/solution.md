# Q08 · Expose the front end with NodePort

## How do the ports connect?

The existing nginx process listens on 80. Declare the container port, then select the front-end Pods through a Service that exposes an additional port on each node.

## Update the existing nginx container

The strategic patch targets the container by name. Preserve the image and the Deployment labels.

```bash
kubectl -n spline-reticulator patch deploy front-end \
  --patch-file q08/patch.yaml
kubectl -n spline-reticulator rollout status deploy/front-end
```

## Publish port 80

Let Kubernetes assign the node port. Confirm the Service has ready endpoints.

```bash
kubectl -n spline-reticulator expose deploy front-end \
  --name=front-end-svc --type=NodePort \
  --port=80 --target-port=80 --protocol=TCP
kubectl -n spline-reticulator get svc,endpointslice
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q8 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/services-networking/service/#type-nodeport)
