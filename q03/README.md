# Q03 · Prepare a container runtime node

**Environment**   Ubuntu 22.04 AMD64 VM

Run once from the repository root.

```bash
bash setup.sh 3
```

## Assignment

- Use a disposable *Ubuntu 22.04 AMD64 VM* with Docker Engine. Install the staged *cri-dockerd* package with dpkg. Enable and start *cri-docker*.
- Turn on bridge iptables filtering and IPv4 and IPv6 forwarding. Set the connection tracking maximum to *196608*.
- Keep the settings in */etc/sysctl.d/99-harbor.conf*. Verify them after a VM reboot.

## Evidence

This is a host check. It compares boot IDs, installed package version, service state, file contents and all four running kernel values. Use the same VM after reboot.

```bash
bash answer.sh 3
```

[Read the guided solution](solution.md) after your attempt.
