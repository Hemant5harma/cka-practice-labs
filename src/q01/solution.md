# Q01 · Autoscale Apache

## What is the CPU percentage based on?

The autoscaler compares CPU usage with the Pod’s CPU request. Here 50m of usage against a 100m request gives 50% utilization.

## Inspect the target

Check its namespace and CPU request. A missing Metrics API can leave the live percentage unknown without changing the HPA configuration.

```bash
kubectl -n autoscale get deploy apache-server -o yaml
kubectl explain hpa.spec.behavior.scaleDown
```

## Apply the HPA

The autoscaling/v2 manifest sets the bounds to 1 and 4. The 30-second window belongs under behavior.scaleDown. The highest recent recommendation delays a reduction.

```bash
kubectl apply -f q01/answer.yaml
kubectl -n autoscale get hpa apache-server
kubectl -n autoscale describe hpa apache-server
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q1 check
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/)
