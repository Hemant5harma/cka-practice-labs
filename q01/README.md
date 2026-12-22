# Q01 · Scale a forecast service

**Standalone lab** · Existing practice cluster with Metrics API or permission to install it. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q1 -o q1
bash q1 --q
bash q1 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- At the port, the forecast dashboard gets short traffic spikes. In *tide*, scale the *forecast* Deployment with an HPA called *forecast-scale*.
- Keep *2–5 replicas* and target *60% average CPU utilization*.
- Give downscaling a *45-second stabilization window* to smooth short dips.

## Evidence

The checker reads the target, replica range, CPU policy and stabilization window, then requires live CPU metrics and a ready Deployment.

```bash
bash q1 --c
```

Read the worked solution with `bash q1 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 1` and `bash answer.sh 1` in the repository root. [Full-kit solution](solution.md)
