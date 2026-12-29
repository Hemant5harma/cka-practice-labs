# Testing and maintaining the labs

The [student guide](../README.md) has a separate command for each lab. The [offline teaching deck](index.html) can be opened from a downloaded copy. Use the arrow keys for slides, M for the chapter menu, N for instructor notes, F for fullscreen and H to hide controls.

## Local test results

All 14 Kubernetes exercises passed against live resources on two temporary single-node kind clusters. The test used kind 0.30.0, Kubernetes and kubectl 1.34.0, Helm 3.18.6 and Bash on Linux. Q6 used a cluster created without a CNI. Q13 ran on that cluster after Calico was installed. The other Kubernetes tests used a separate cluster.

The Q3 package was downloaded and its checksum and package metadata verified. Eight simulated cases tested the host grader. Installing the package, changing live kernel settings and rebooting still need a disposable Ubuntu amd64 machine. Hosted Killercoda sessions and public downloads of this local revision were outside these tests.

| Lab | Result | Evidence |
| --- | --- | --- |
| Q1 | 6/6 | Target, bounds, CPU metric and downscale window matched. Live CPU availability is informational. |
| Q2 | 4/4 | Traefik returned HTTP 200 and the echo backend marker for the requested host and path. |
| Q3 | Simulated | Accepted both package version formats. Rejected a wrong version, disabled or inactive service, wrong live value, missing setting and later override. |
| Q4 | 5/5 | Both containers had the same requests, limits stayed intact and three replicas became ready. The practice rubric reserves 5–40% of the measured available capacity. |
| Q5 | 6/6 | The sidecar shared the original writer’s volume and logged new timestamps. |
| Q6 | 5/5 | Calico enforced a temporary deny policy. Traffic resumed after removal. |
| Q7 | 4/4 | The default, provisioner, binding mode and workload snapshot matched. The optional controller manifest was checked with client dry-run. |
| Q8 | 6/6 | A request from the running Pod reached nginx through the NodePort. |
| Q9 | 5/5 | Disabling preemption earned 4/5 even with a successful rollout. Resetting and using the correct policy earned 5/5. |
| Q10 | 8/8 | The Helm release matched the rendered inventory without CRDs. The server was ready. |
| Q11 | 8/8 | The file referenced the new claim. MariaDB mounted the original PV and passed its health check. |
| Q12 | 7/7 | The new Traefik controller served HTTPS before and after cutover. The offline test verifies that failed prechecks block deletion. |
| Q13 | 5/5 | The broad sample allowed the guest and failed grading. After reset the narrow sample allowed only the frontend workload. |
| Q14 | 5/5 | The controller components were ready and both files matched current kubectl output. |
| Q15 | 4/4 | The TLS 1.3 response succeeded and TLS 1.2 failed at negotiation. |

The grader checks observable state. It cannot establish every command used or prove that the student tested before a manual deletion. Q7 does not provision a disk, Q9 does not force an eviction and Q10 compares resource identities. For Q3 a change in boot ID is reported separately from the live and saved settings.

## Rebuild and test

Edit the numbered directories under `src/`. Each `lab.sh` contains its assignment, two hints and lab-specific functions. The sibling manifests and solution guide are build inputs. Shared Bash code lives in `src/lib/`. The root scripts are generated downloads. Keep them in sync with the source.

```bash
bash src/build.sh 5   # Rebuild Q5 only
bash src/build.sh     # Rebuild all scripts locally without running setup
bash tests/run.sh     # Run offline tests, including Q3 simulations
```

The teaching deck was checked in Chromium for overflow on all 92 lab slides. The offline suite checks the generated files against their sources, parses Bash, tests the read-only commands and exercises setup, resume, grading and safety checks using simulated tools. It checks that all 15 paste commands reproduce the local downloads byte for byte. It needs Bash, curl, gzip, base64 and standard shell utilities. Run `bash tests/node.sh` for Q3 alone.

## Verify a lab on a disposable cluster

In a fresh working folder with the correct kubectl context, run setup, check the unsolved state, complete the task, then check again. The instructor tool below applies the reference changes after confirmation. It expects an untouched starter. The student command `bash q5 solution` only prints instructions.

```bash
bash q5 setup
bash q5 check                 # Expect a nonzero status before solving
bash src/solve.sh 5           # Optional, from the full checkout
kubectl -n default rollout status deploy/synergy-leverager
bash q5 check
```

A check returns 0 on a full pass, 1 for failed requirements and 2 when only readiness checks are pending. A missing tool or failed API call can also produce a nonzero exit. Inspect messages before retrying. For Q12 run `bash q12 cutover` after the new resources are ready. For Q3 follow `bash q3 solution` on the dedicated VM and repeat the check after a reboot when the session supports it.
