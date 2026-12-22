# Q03 · Prepare a container runtime node

## What survives a node restart?

A service can run today and stay disabled at boot. *systemd* handles the service lifecycle. Files in *sysctl.d* supply kernel settings when the host starts.

Use this chapter only on the separate disposable VM. Show the distinction between enabled and active. Record the original boot ID during setup. After reboot the checker reads the kernel again and compares it with the file.

## Install the staged package

Run setup once before beginning. Review the package and verify its origin. Use the VM with a running Docker service. Load the kernel modules now and arrange for them to load at boot.

```bash
systemctl is-active docker
sudo dpkg -i q03/cri-dockerd_*.deb
sudo systemctl enable --now cri-docker.service
sudo modprobe br_netfilter
sudo modprobe nf_conntrack
printf '%s\n' br_netfilter nf_conntrack | \
  sudo tee /etc/modules-load.d/harbor.conf
```

## Load the same four values now and at boot

Inspect the supplied file before installing it. The last command applies the file to the running kernel. Reboot this disposable VM from its console when ready.

```bash
cat q03/harbor.conf
sudo install -m 644 q03/harbor.conf \
  /etc/sysctl.d/99-harbor.conf
sudo sysctl -p /etc/sysctl.d/99-harbor.conf
```

## Verify after a real reboot

Reconnect to the same VM. Check for enabled and active. Expect 1, 1, 1 and 196608 in order. Do not rerun setup after boot because it records the starting boot ID.

```bash
systemctl is-enabled cri-docker
systemctl is-active cri-docker
sysctl net.bridge.bridge-nf-call-iptables \
  net.ipv6.conf.all.forwarding \
  net.ipv4.ip_forward \
  net.netfilter.nf_conntrack_max
```

## Grade your attempt

This is a host check. It compares boot IDs, installed package version, service state, file contents and all four running kernel values. Use the same VM after reboot.

```bash
bash answer.sh 3

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://mirantis.github.io/cri-dockerd/usage/using-with-kubernetes/)
- [Reference 2](https://man7.org/linux/man-pages/man5/sysctl.d.5.html)
