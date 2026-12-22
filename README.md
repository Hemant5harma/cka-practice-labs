# Harbor 15 · Kubernetes practice labs in Bash

Fifteen original port-operations exercises for learning Kubernetes administration. Open **index.html** in a desktop browser for the teaching deck. No web server is needed. The practicals run separately on real Kubernetes clusters. This is independent practice material.

**[Download Q1 setup](https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q1)** · [Read Q1](q01/README.md) · [Download all 15 labs and the deck](https://github.com/Hemant5harma/cka-practice-labs/archive/refs/heads/main.zip) · [Test results](VALIDATION.md)

## Try Q1 with one Bash file

Open a fresh [Killercoda Kubernetes playground](https://killercoda.com/playgrounds/scenario/kubernetes) or another disposable practice cluster. Use its existing terminal with Bash, curl and a working kubectl. **Download again if you have the old version.**

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q1 -o q1
bash q1 --setup
```

Check the context printed on screen. If the cluster has no Metrics API, type `y` to allow the lab to install [Metrics Server](https://github.com/kubernetes-sigs/metrics-server) for this playground. It creates cluster-wide permissions and skips kubelet certificate verification. Use only on a disposable lab. Existing metrics installations are left alone.

When the question appears, solve it with kubectl. Then run

```bash
bash q1 --check
```

The checker reads live resources and scores seven items. It waits briefly for CPU samples and replica readiness. A pending result means you can check again after the controller catches up.

| Command | What it does |
|---|---|
| `bash q1 --question` | Show the assignment again |
| `bash q1 --solution` | Print an explained solution without applying it |
| `bash q1 --reset` | After confirmation, remove the named answer and recreate the starter Deployment |
| `bash q1 --help` | List commands |

Repeating setup preserves your attempt. Q1 uses the `tide` namespace and stops if another exercise owns it. Reset leaves Metrics Server and unrelated resources in place. No kind, Docker, repository clone or kubeconfig changes are needed for this version.

## All 15 exercises

Extract the full ZIP above or clone the repository.

```bash
git clone https://github.com/Hemant5harma/cka-practice-labs.git
cd cka-practice-labs
```

The remaining instructions cover the full kit, which uses dedicated clusters. For standalone Q1 on a playground, you can stop here.

Use Bash on Linux or Git Bash on Windows. The scripts use Bash and standard shell tools. You can start with the question files immediately. Open a terminal in the extracted folder containing lab.sh.

| What you want to do | What you need |
|---|---|
| Read a question or display the deck | Bash for the question files or a browser for index.html |
| Run the lab scripts | Bash and standard shell utilities such as awk, grep, sed, sort, diff, mktemp, od and sha256sum |
| Create the dedicated Kubernetes clusters | A running Docker engine with Linux containers and kind 0.30.0. Students using an instructor-prepared cluster can skip creation |
| Work with Kubernetes | kubectl and the dedicated context below. Q03 uses a VM instead |
| Install the training controllers | Helm 3 for Q02, Q10 and Q12 setup. Q10 also uses Helm to solve and grade |
| Check HTTP and HTTPS | curl for Q02, Q03, Q12 and Q15. Use a TLS 1.3 capable curl. OpenSSL generates certificates in Q12 and Q15 and checks the TLS 1.2 rejection in Q15 |

The scripts never install tools on your workstation. Creating clusters, pulling images, setting up controllers and staging the Q03 Debian package require internet access or a suitable cache. The deck itself works offline. For a small machine, finish the main group before starting the network group.

### Main cluster

Skip creation when your instructor has already provided the prepared kind-harbor15 context. Otherwise run these commands once in the repository root. In Git Bash you can use pwd -W instead of pwd to obtain a native Windows directory if needed.

~~~bash
export KUBECONFIG="$PWD/main.kubeconfig"
kind create cluster --name harbor15 --image kindest/node:v1.34.0 \
  --kubeconfig "$KUBECONFIG" --wait 180s
kubectl config current-context
kubectl get nodes
~~~

### First exercise

~~~bash
bash lab.sh show 1
bash setup.sh 1
# Try the task yourself, then check the live result.
bash answer.sh 1
~~~

Use bash solve.sh 1 only when you want the reference solution to change an untouched lab. After the rollout finishes, run bash answer.sh 1 again.

- Run setup once per task. Setup creates named fixtures and can install the pinned controllers needed by that exercise. It stops on conflicting task namespaces. If setup already succeeded, resume your attempt instead of rerunning it.
- Read the question first. Use each question's solution.md for the guided answer, exact commands and manual checks. The deck shows the same flow and uses relative paths from this folder.
- A final PASS and exit status 0 mean the listed automated checks succeeded. An incomplete rollout, missing tool, wrong context, absent output file or failed assertion returns a nonzero status. Diagnose the first failed condition. Check `kubectl get pods -A` and events before retrying. A nonzero result may be an environment problem.
- To demonstrate the reference answer on **untouched** fixtures, run `bash solve.sh 1`, wait for readiness and then run the check. Solve changes the lab. Avoid running it on top of an attempt. Use the manual guide to fix an existing object. Q03 requires explicit confirmation before any system changes and a manual reboot. Q12 also requires the guarded cutover below.
- Restore the correct KUBECONFIG in each new terminal. Never point the kit at an existing workload cluster. The script checks both context and node name. Manual kubectl commands use whichever context is active.

## Choose a lab

**Main cluster** uses main.kubeconfig and context kind-harbor15. Start here for all exercises except 03, 06 and 13.

**Network cluster** is a second kind cluster. Use it only for 06 and 13. Its initial NotReady status is intentional. These two exercises must be done in order. Wait for each setup command to finish successfully before applying a policy.

```bash
export KUBECONFIG="$PWD/net.kubeconfig"
kind create cluster --name harbor-net --image kindest/node:v1.34.0 \
  --config q06/cluster.yaml --kubeconfig "$KUBECONFIG"
bash setup.sh 6
bash lab.sh show 6
# Complete the installation in q06/solution.md or use the reference solver.
# Wait until the workloads in channel are Ready.
bash answer.sh 6
bash setup.sh 13
bash lab.sh show 13
# After applying one policy, run the checker.
bash answer.sh 13
# Return to the main cluster when finished.
export KUBECONFIG="$PWD/main.kubeconfig"
```

**Node exercise 03** uses a disposable Ubuntu 22.04 AMD64 systemd VM with Docker Engine already running, sudo, curl, iptables and the package dependencies. Copy the folder to the VM. The scripts run directly in Bash. Run setup once to fetch and verify the pinned .deb and record the boot ID. Follow [the node guide](q03/solution.md). Reboot the VM and run `bash answer.sh 3` on the same copy. Never apply the kernel changes to a shared host or the Docker Desktop VM.

## Question index

| Lab | Assignment | Environment |
|---|---|---|
| 01 | [Scale a forecast service](q01/README.md) | Main |
| 02 | [Publish the radar health endpoint](q02/README.md) | Main |
| 03 | [Prepare a container runtime node](q03/README.md) | Ubuntu VM |
| 04 | [Budget three WordPress replicas](q04/README.md) | Main |
| 05 | [Stream a cargo journal](q05/README.md) | Main |
| 06 | [Bring a new cluster online](q06/README.md) | Network |
| 07 | [Change the default storage class](q07/README.md) | Main |
| 08 | [Make the visitor kiosk reachable](q08/README.md) | Main |
| 09 | [Give the courier scheduling priority](q09/README.md) | Main |
| 10 | [Deploy Argo CD with existing CRDs](q10/README.md) | Main |
| 11 | [Reconnect the archive database](q11/README.md) | Main |
| 12 | [Move the quay endpoint to Gateway API](q12/README.md) | Main |
| 13 | [Restrict access to stock records](q13/README.md) | Network |
| 14 | [Prepare a cert-manager handover](q14/README.md) | Main |
| 15 | [Enforce TLS 1.3 at customs](q15/README.md) | Main |

## What changes in the lab

- Q01 installs Metrics Server if absent. The insecure kubelet certificate option is scoped to this disposable kind exercise. It is unsuitable for production.
- Q02 and Q12 install Traefik on the main cluster if needed. Q12 also installs Envoy Gateway. The generated certificates in Q12 and Q15 are valid for seven days. No hosts file changes, external IP pool or public endpoints are needed. The local probes forward ports on loopback only.
- Q06 installs the Calico operator and custom resources from v3.32.0 manifests. The checker briefly creates the close-pier NetworkPolicy in channel and removes it in an exit trap. If a process is forcibly terminated, inspect this rule before retrying. Q13 verifies three source clients and checks that the sample files are unchanged.
- Q07 changes the default StorageClass on the disposable cluster. Q09 adds cluster-wide priorities. Q11 uses a single-node teaching volume on the kind node and generates a disposable password.
- Q10 installs the chart’s three CRDs during setup. The solution adds the official argo Helm repository, renders to q10/rendered.yaml and installs a pinned practice release. Keep generated manifests private. Q14 installs cert-manager and compares exports against the current cluster. Rerun the exports after recreating a cluster.
- Q12 runs the new route through the actual Envoy Service. A local kind cluster can report AddressNotAssigned without an external load balancer. The checker requires a programmed listener, resolved references, an accepted route and a successful certificate-verified HTTPS response. After applying the new resources and inspecting results, run `bash lab.sh cutover 12`. It verifies the new endpoint before deleting only quay/dock and repeats the test. Then use `bash answer.sh 12`. External DNS and public reachability are outside this lab.
- The tests assess specified outcomes, not the history of every command. For example, the Q10 grader checks release settings, a matching non-hook inventory and CRD omission, not byte-for-byte identity of every rendered field. The lab is for self-study. Leave the reference files and test code unchanged.

## Resetting a lab

Keep your work outside the cluster before resetting. The following optional commands permanently remove the named disposable clusters and all their data. Run only for clusters you created for this kit. Recreate the relevant cluster to start a fresh round. A reset of harbor-net also resets Q06.

```bash
kind delete cluster --name harbor15 --kubeconfig "$PWD/main.kubeconfig"
kind delete cluster --name harbor-net --kubeconfig "$PWD/net.kubeconfig"
```

## For instructors

Capture index.html and a terminal as separate recording scenes. Use **N** for a separate notes window, **M** for the chapter menu, **F** for fullscreen, **H** to hide controls, and the arrow keys to move. Run setup before recording. Open each chapter with the diagram. Ask viewers to predict a result before showing the assignment. Demonstrate the manual check before showing the optional grader.

Read [validation results](VALIDATION.md) for tested behavior and limits. The [live test log](validation.log) contains the successful check results. Run `bash test-node.sh` for five simulated node-grader tests.

For a recording, share the Q1 download link or the repository URL in your description. The deck runs in a browser and the Bash exercises run in a terminal.

