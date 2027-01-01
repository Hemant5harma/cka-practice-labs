# CKA practice labs

Practice 15 Kubernetes administration tasks, from autoscaling Apache to migrating an Ingress to the Gateway API. Each lab is a standalone Bash script with a starter, two hints, a worked solution and a grader.

[Choose a lab](#pick-a-question) · [Offline slides](#offline-slides) · [Build and test](#build-and-test)

## Start your first lab

Choose a disposable environment. Some exercises change cluster-wide resources or host settings.

- **Q3 and Q6** use a fresh [Killercoda Ubuntu playground](https://killercoda.com/playgrounds/scenario/ubuntu) with Docker.
- **All other questions** use the control-plane terminal of a [Killercoda Kubernetes playground](https://killercoda.com/playgrounds/scenario/kubernetes) or a disposable cluster with working kubectl. Q13 needs NetworkPolicy enforcement.

For a first attempt, open the Kubernetes playground and run this in a fresh, writable folder. It downloads only [Q5](#q5), prepares the log-writing Deployment and prints the assignment.

```bash
wget -nv -O q5 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q5 && bash q5 setup
```

Add the sidecar described in the assignment, then run `bash q5 check` in the same folder. Try `bash q5 hint` if you get stuck.

## Offline slides

Download the HTML file and open it in a browser. Each deck works offline.

| Deck | When to use it |
| --- | --- |
| [CKA Practice](docs/index.html) | Follow the current `q1`–`q15` scripts. Q1 starts with Apache in the `autoscale` namespace. |
| [Harbor 15](index.html) | Revisit the original scenarios. Q1 uses the `forecast` Deployment in `tide`. Resource names and tasks differ from the current labs. |

Use **←** and **→** to move between slides, **M** for chapters, **N** for presenter notes, **F** for fullscreen and **H** to toggle controls.

## Pick a question

| Lab | Topic | Namespace or scope |
| --- | --- | --- |
| [Q1](#q1) | Autoscale Apache | autoscale |
| [Q2](#q2) | Route requests to the echo service | sound-repeater |
| [Q3](#q3) | Configure cri-dockerd and kernel settings | Ubuntu VM |
| [Q4](#q4) | Balance three WordPress replicas | relative-fawn |
| [Q5](#q5) | Stream a shared application log | default |
| [Q6](#q6) | Bring a new cluster online | Ubuntu VM |
| [Q7](#q7) | Set the default StorageClass | Cluster-wide |
| [Q8](#q8) | Expose the front end with NodePort | spline-reticulator |
| [Q9](#q9) | Set priority and allow preemption | priority |
| [Q10](#q10) | Deploy Argo CD with existing CRDs | argocd |
| [Q11](#q11) | Reconnect MariaDB storage | mariadb |
| [Q12](#q12) | Migrate web to Gateway API | default |
| [Q13](#q13) | Choose the narrowest NetworkPolicy | frontend and backend |
| [Q14](#q14) | Export cert-manager information | cert-manager |
| [Q15](#q15) | Require TLS 1.3 in NGINX | nginx-static |

## Practice in the same terminal

Replace `5` with your question number. Keep the same folder and cluster for the whole attempt. Setup saves the Kubernetes namespace ID in the lab folder so the grader can recognize your attempt.

```bash
bash q5             # Read the question again
bash q5 check       # Grade your current work
bash q5 hint        # Get a clue
bash q5 hint 2      # Get a more specific clue
bash q5 solution    # Read the full answer without applying it
bash q5 reset       # Restart or see safe recovery instructions
bash q5 setup       # Resume an existing attempt
bash q5 help        # Show commands and shortcuts
```

Each check reports `[PASS]`, `[FAIL]` or `[WAIT]`. Fix failed items, allow time for pending rollouts and run `check` again. A score of 100% means all automated checks passed. The shortcuts `--q`, `--s`, `--c`, `--so`, `--r` and `--h` still work.

**Starting over?** Reset asks before discarding an answer. Q3, Q6 and Q11 give recovery instructions to protect host settings, networking and data. Shared controllers stay installed. Use a fresh playground and folder for a clean start.

**Already have the script locally?** Run `bash q5 setup` directly. If wget is unavailable, use `curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q5 -o q5 && bash q5 setup`.

## Copy one setup command from GitHub

These downloads use the published `main` branch. Local edits become available there only after publishing.

The commands below replace any existing file of the same name. Use `bash qN setup` to resume without downloading again. A new playground needs a fresh setup. Save your work before the session ends.

Q2, Q10 and Q12 use Helm. On Linux amd64, setup can install missing tools after confirmation if `/usr/local/bin` is writable. Downloads require Internet access.

Q2, Q12 and Q15 use lab hostnames. If prompted on Killercoda, approve the local hosts entry to run the question’s curl command as written. Otherwise use the printed `--resolve` command from a cluster node. Grading uses port forwarding and works without a hosts entry.

### Q1

**Autoscale Apache** · Inspect the existing Apache Deployment. CPU samples require a Metrics API. The grader can evaluate the HPA configuration without live samples.

```bash
wget -nv -O q1 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q1 && bash q1 setup
```

### Q2

**Route requests to the echo service** · Setup supplies a Traefik Ingress controller and an echo Service. Use the control-plane terminal for the HTTP test.

```bash
wget -nv -O q2 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q2 && bash q2 setup
```

### Q3

**Configure cri-dockerd and kernel settings** · Open the [Ubuntu playground](https://killercoda.com/playgrounds/scenario/ubuntu) with Docker running, systemd and root access on amd64. Setup verifies the supplied Jammy package in your home directory. It leaves installation to you. Check before rebooting. Only reboot if you can reconnect to the same VM.

```bash
wget -nv -O q3 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q3 && bash q3 setup
```

### Q4

**Balance three WordPress replicas** · Setup measures the CPU and memory still available to schedule on one node. The practice grader accepts 5–40% headroom for each resource. The task leaves the precise margin to your judgment.

```bash
wget -nv -O q4 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q4 && bash q4 setup
```

### Q5

**Stream a shared application log** · Inspect the existing writer before adding the sidecar. Keep its original configuration intact except for the shared mount.

```bash
wget -nv -O q5 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q5 && bash q5 setup
```

### Q6

**Bring a new cluster online** · Open a fresh [Ubuntu playground](https://killercoda.com/playgrounds/scenario/ubuntu) with Docker and no Kubernetes context. Prefer at least 4 GB of RAM. Setup offers to install missing kind and kubectl binaries, then creates an isolated cluster with no CNI. Allow time for image pulls. Pending Pods are expected.

```bash
wget -nv -O q6 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q6 && bash q6 setup
```

### Q7

**Set the default StorageClass** · Setup uses an existing Rancher local-path provisioner or supplies it in kube-system. Start with a cluster where the class local-path does not yet exist.

```bash
wget -nv -O q7 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q7 && bash q7 setup
```

### Q8

**Expose the front end with NodePort** · Setup provides nginx in the front-end Deployment. The grader tests the assigned NodePort from inside the cluster.

```bash
wget -nv -O q8 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q8 && bash q8 setup
```

### Q9

**Set priority and allow preemption** · Setup supplies user priorities and competing workloads. A successful rollout can occur without eviction if the node has spare capacity.

```bash
wget -nv -O q9 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q9 && bash q9 setup
```

### Q10

**Deploy Argo CD with existing CRDs** · Setup preinstalls the three CRDs. Allow room for Argo CD and keep the rendered file private.

```bash
wget -nv -O q10 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q10 && bash q10 setup
```

### Q11

**Reconnect MariaDB storage** · Use a disposable cluster that permits a retained hostPath volume. Setup provides one PV and saves the Deployment template in your home directory.

```bash
wget -nv -O q11 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q11 && bash q11 setup
```

### Q12

**Migrate web to Gateway API** · Setup supplies separate Traefik controllers for Ingress and Gateway API, the Gateway API definitions and a TLS certificate. Once your new route works, `bash q12 cutover` verifies HTTPS before deleting the old Ingress and checks again afterward.

```bash
wget -nv -O q12 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q12 && bash q12 setup
```

### Q13

**Choose the narrowest NetworkPolicy** · Use a Kubernetes cluster with NetworkPolicy enforcement. You can also reuse the cluster after completing Q6. Setup supplies three samples in `~/netpol`.

```bash
wget -nv -O q13 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q13 && bash q13 setup
```

### Q14

**Export cert-manager information** · Setup installs cert-manager if absent. Start with no existing `~/resources.yaml` or `~/subject.yaml`.

```bash
wget -nv -O q14 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q14 && bash q14 setup
```

### Q15

**Require TLS 1.3 in NGINX** · Use a node with OpenSSL and a TLS 1.3 capable curl. The grader checks both a successful TLS 1.3 response and a protocol rejection for TLS 1.2.

```bash
wget -nv -O q15 https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q15 && bash q15 setup
```

## Build and test

The scripts `q1` through `q15` at the repository root are generated downloads. Edit the source files below and commit the rebuilt scripts alongside your changes.

| Path | Contents |
| --- | --- |
| [src/q01](src/q01) through [src/q15](src/q15) | Each lab’s assignment, hints and grader in `lab.sh`, plus its solution guide and any manifests |
| [src/lib](src/lib) | Shared commands, grading helpers and cluster checks |
| [src/build.sh](src/build.sh) | Builds the standalone scripts and generates paste commands |
| [src/solve.sh](src/solve.sh) | Instructor tool that applies reference changes after confirmation. Use `bash q5 solution` to read an answer without applying it. |
| [tests](tests) | Offline checks for the generated scripts and simulated grading scenarios |

From the repository root, rebuild the lab you edited or rebuild all 15, then run the offline tests.

```bash
bash src/build.sh 5   # Rebuild only Q5
bash src/build.sh     # Rebuild all 15 labs
bash tests/run.sh     # Check the generated scripts and run offline tests
```

### Try a local revision in Killercoda

After rebuilding, generate a command that transfers your local script to a fresh playground without publishing it to GitHub.

```bash
bash src/build.sh --paste 5
```

Copy the printed line into the playground terminal and press Enter. It recreates `q5` and runs setup. On Wayland, use `bash src/build.sh --paste 5 | wl-copy` to copy the line directly.

See the [validation notes](docs/VALIDATION.md) for test dependencies, per-lab results and steps to verify a lab on a disposable cluster.
