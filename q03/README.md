# Q03 · Prepare a container runtime node

**Standalone lab** · Ubuntu 22.04 AMD64 VM with Docker, systemd, curl and reboot access. Use only a disposable environment.

```bash
curl -fsSL https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/q3 -o q3
bash q3 --q
bash q3 --s
```

[Environment and setup details](../README.md#pick-any-question)

## Assignment

- Use a disposable *Ubuntu 22.04 AMD64 VM* with Docker Engine. Install the staged *cri-dockerd* package with dpkg. Enable and start *cri-docker*.
- Turn on bridge iptables filtering and IPv4 and IPv6 forwarding. Set the connection tracking maximum to *196608*.
- Keep the settings in */etc/sysctl.d/99-harbor.conf*. Verify them after a VM reboot.

## Evidence

This is a host check. It compares boot IDs, installed package version, service state, file contents and all four running kernel values. Use the same VM after reboot.

```bash
bash q3 --c
```

Read the worked solution with `bash q3 --so`. For the [full kit](../README.md#full-repository-workflow), use `bash setup.sh 3` and `bash answer.sh 3` in the repository root. [Full-kit solution](solution.md)
