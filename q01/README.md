# Q01 · Scale a forecast service

Open a disposable Kubernetes playground and run these commands in its terminal.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q1 -o q1
bash q1 --setup
```

If prompted, approve the lab-only Metrics Server installation with `y` on a disposable cluster. [Setup details](../README.md#try-q1-with-one-bash-file)

## Assignment

- At the port, the forecast dashboard gets short traffic spikes. In *tide*, scale the *forecast* Deployment with an HPA called *forecast-scale*.
- Keep *2–5 replicas* and target *60% average CPU utilization*.
- Give downscaling a *45-second stabilization window* to smooth short dips.

## Evidence

The checker reads the target, replica range, CPU policy and stabilization window, then requires live CPU metrics and a ready Deployment.

```bash
bash q1 --check
```

Run `bash q1 --solution` for a printable example. If you are using the full kind kit instead, use `bash setup.sh 1` and `bash answer.sh 1` in the repository root.

[Read the guided solution](solution.md) after your attempt.
