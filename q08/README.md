# Q08 · Make the visitor kiosk reachable

**Standalone lab** · Cluster with NodePort networking. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q8 -o q8
bash q8 --q
bash q8 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- In *lobby*, the existing *kiosk* Deployment runs nginx. Declare *80/TCP* on its kiosk container.
- Create a *NodePort* Service named *kiosk-public* with port and targetPort both set to *80/TCP*.
- Let Kubernetes allocate the node port. Request the home page from the supplied *probe* client.

## Evidence

The checker reads the assigned port and sends a request from the probe Pod through the node IP. It expects the nginx home page.

```bash
bash q8 --c
```

Read the worked solution with `bash q8 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 8` and `bash answer.sh 8` in the repository root. [Full-kit solution](solution.md)
