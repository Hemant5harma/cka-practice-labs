# Q01 · Scale a forecast service

## What is the denominator in CPU utilization?

For two ready Pods with full metrics, the simplified estimate is *ceil(2 × 90 / 60) = 3*. The controller also considers tolerance, missing data and recent recommendations.

Start with 60m on a 100m request. Ask what happens at 90m. Move the slider and pause before showing the question. Explain why an absent CPU reading is different from zero. The window uses the highest recent recommendation when scaling down.

## Find the request and the metric

Read the Pod template before creating an HPA. The configured CPU request is the denominator. Metrics Server supplies the usage sample.

```bash
kubectl -n tide get deploy forecast -o yaml
kubectl -n tide top pods
kubectl explain hpa.spec.behavior.scaleDown
```

## Connect the controller to forecast

Use autoscaling/v2. A namespaced target reference connects this new controller to the existing Deployment.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: forecast-scale
  namespace: tide
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: forecast
  minReplicas: 2
  maxReplicas: 5
```

## Set the CPU goal and downscale rule

Read both parts as one file. The metric drives the replica calculation. The 45-second window applies only when scaling down.

```yaml
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 60
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 45
```

## Read live CPU alongside the target

Apply the complete file. Expect a numerical current CPU value against 60%, a 2–5 range and ScalingActive=True. If the reading stays unknown, check requests and Metrics Server.

```bash
kubectl apply -f q01/answer.yaml
kubectl -n tide get hpa forecast-scale
kubectl -n tide describe hpa forecast-scale
```

## Grade your attempt

The checker reads the target, replica range, CPU policy and stabilization window, then requires live CPU metrics and a ready Deployment.

```bash
bash answer.sh 1

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/)
