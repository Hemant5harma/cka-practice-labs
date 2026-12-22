# Q06 · Bring a new cluster online

**Standalone lab** · CNI-free kind cluster. Read `bash q6 --q` first. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q6 -o q6
bash q6 --q
bash q6 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- The *harbor-net* cluster starts without a CNI. Its Pod subnet is *192.168.0.0/16*. Choose between standalone Flannel and *Calico v3.32.0*.
- Use versioned manifests to provide Pod networking *and* enforce Kubernetes NetworkPolicy.
- Show that *channel/probe* can reach *pier*, loses access under a temporary policy and regains it afterward.

## Evidence

The checker confirms the Calico version and pool. It adds a temporary deny rule in channel, removes it and tests the same address again.

```bash
bash q6 --c
```

Read the worked solution with `bash q6 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 6` and `bash answer.sh 6` in the repository root. [Full-kit solution](solution.md)
