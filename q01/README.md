# Q01 · Scale a forecast service

**Environment**   kind-harbor15

**[Download the standalone Bash file](https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q1)** and follow the [one-file quick start](../README.md#try-q1-with-one-bash-file) to practice without cloning the repository.

If you have the full repository and a prepared cluster, run once from the repository root.

```bash
bash setup.sh 1
```

## Assignment

- At the port, the forecast dashboard gets short traffic spikes. In *tide*, scale the *forecast* Deployment with an HPA called *forecast-scale*.
- Keep *2–5 replicas* and target *60% average CPU utilization*.
- Give downscaling a *45-second stabilization window* to smooth short dips.

## Evidence

The checker reads the target, replica range, CPU policy and stabilization window, then requires live CPU metrics and a ready Deployment.

```bash
bash answer.sh 1
```

[Read the guided solution](solution.md) after your attempt.
