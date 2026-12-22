# Harbor 15 · Bash validation

This edition uses Bash for setup, reference solutions, checks and the Gateway cutover. The question resources remain standard Kubernetes YAML and the offline viewer runs in a browser.

## Standalone commands

All 15 files passed Bash syntax checks. The short and long forms of help, question and solution returned matching text. We exercised setup and grading on two disposable local kind clusters, separate from Killercoda. We checked the initial unsolved states, applied the kit's reference changes and reran the graders. Q5, Q7 and Q13 also passed reset and retry tests. Q13 rejected the broader amber policy. Q12 rejected an unfinished migration before cutover and served the required response on both sides of the Ingress removal.

The Q3 host grader was tested with simulated command output. Its package installation and reboot still require a disposable Ubuntu VM. No hosted playground run is claimed.

## Coverage

Two fresh, single-node kind clusters ran Kubernetes v1.34.0 with Docker Desktop. The tests used Git Bash on Windows, kind 0.30.0, kubectl 1.36.1 and Helm 3.18.6. We used the Bash scripts in this kit, including the setup for controllers. All 14 Kubernetes exercises passed checks on live resources after reconciliation. Question 03 has five simulated tests. A live installation and reboot on an Ubuntu 22.04 VM remain unverified.

| Q | Tested result |
|---|---|
| 01 | HPA reads a live CPU measurement with the required target, bounds and downscale window. |
| 02 | Traefik routes the Host header and path to the correct HTTP 200 response. |
| 03 | The Bash simulation accepts a valid state and rejects the same boot ID, a disabled service, incorrect live settings and absent persistence. |
| 04 | Three WordPress replicas roll out with the requested resources and unchanged limits. |
| 05 | A reader sharing the writer's volume emits changing timestamps. |
| 06 | Calico allows traffic before a temporary deny policy, blocks during it and allows traffic after removal. |
| 07 | Exactly one default, delayed binding, retained standard class and a ready provisioner. Dynamic volume creation is outside the check. |
| 08 | A client reaches the nginx backend through the allocated NodePort. |
| 09 | The workload uses the calculated priority. Its neighbor is unchanged. Forced eviction is outside the check. |
| 10 | The pinned Helm release matches the rendered resource inventory without installing CRDs. The Argo CD server is ready. |
| 11 | The requested existing disk is bound and mounted. MariaDB reports healthy. |
| 12 | The new route serves the expected response with certificate validation before and after the old Ingress is removed. |
| 13 | Three clients connect before enforcement. After the sample is applied, only fleet/scanner connects. |
| 14 | Both cert-manager output files match current kubectl results. |
| 15 | The server returns the expected site over verified TLS 1.3 and an explicit protocol-version alert to a TLS 1.2 client. |

## What the results mean

[Check output](validation.log) lists the successful checks. Early runs also rejected unfinished states, including missing resources, a missing sidecar and unready workloads. Allow time for image downloads. Fix or wait for the reported condition and rerun the grade command without repeating setup.

The checks evaluate observable outcomes on the specified practice clusters. They do not verify historical commands or certify every equivalent YAML representation. Gateway testing uses a direct local connection to the Envoy Service because the lab has no external load balancer. External DNS and public reachability require separate testing.

Run `bash test-node.sh` to test the host checker using simulated command outputs. On a dedicated Ubuntu VM run `bash setup.sh 3`, follow the host solution, reboot, then run `bash answer.sh 3` in the original folder. The host solver requires an interactive confirmation. It never triggers a reboot.

