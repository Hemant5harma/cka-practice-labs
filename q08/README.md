# Q08 · Make the visitor kiosk reachable

**Environment**   kind-harbor15

Run once from the repository root.

```bash
bash setup.sh 8
```

## Assignment

- In *lobby*, the existing *kiosk* Deployment runs nginx. Declare *80/TCP* on its kiosk container.
- Create a *NodePort* Service named *kiosk-public* with port and targetPort both set to *80/TCP*.
- Let Kubernetes allocate the node port. Request the home page from the supplied *probe* client.

## Evidence

The checker reads the assigned port and sends a request from the probe Pod through the node IP. It expects the nginx home page.

```bash
bash answer.sh 8
```

[Read the guided solution](solution.md) after your attempt.
