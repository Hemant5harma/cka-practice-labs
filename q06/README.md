# Q06 · Bring a new cluster online

**Environment**   kind-harbor-net

Run once from the repository root.

```bash
bash setup.sh 6
```

## Assignment

- The *harbor-net* cluster starts without a CNI. Its Pod subnet is *192.168.0.0/16*. Choose between standalone Flannel and *Calico v3.32.0*.
- Use versioned manifests to provide Pod networking *and* enforce Kubernetes NetworkPolicy.
- Show that *channel/probe* can reach *pier*, loses access under a temporary policy and regains it afterward.

## Evidence

The checker confirms the Calico version and pool. It adds a temporary deny rule in channel, removes it and tests the same address again.

```bash
bash answer.sh 6
```

[Read the guided solution](solution.md) after your attempt.
