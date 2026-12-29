# Q03 · Configure cri-dockerd and kernel settings

## What survives a restart?

An active service runs now. Enabling the service arranges startup on subsequent boots. Save kernel settings in sysctl.d and apply them to the current kernel.

## Install the supplied package

Only run these commands on your disposable Ubuntu machine. Setup checked the package checksum. Enable and start the service in one command.

```bash
sudo dpkg -i ~/cri-dockerd_0.4.3.3-0.ubuntu-jammy_amd64.deb
sudo systemctl enable --now cri-docker.service
sudo modprobe br_netfilter
sudo modprobe nf_conntrack
printf '%s\n' br_netfilter nf_conntrack | \
  sudo tee /etc/modules-load.d/cka.conf
```

## Persist and apply the settings

Use a new file in the lab VM. Check for later overrides if a setting changes after restart.

```bash
sudo tee /etc/sysctl.d/99-cka.conf <<'SETTINGS'
net.bridge.bridge-nf-call-iptables=1
net.ipv6.conf.all.forwarding=1
net.ipv4.ip_forward=1
net.netfilter.nf_conntrack_max=131072
SETTINGS
sudo sysctl -p /etc/sysctl.d/99-cka.conf
```

## Verify service and kernel state

Expect enabled, active and the four configured values. Repeat after reboot if your VM supports reconnecting to the same session.

```bash
systemctl is-enabled cri-docker
systemctl is-active cri-docker
sysctl net.bridge.bridge-nf-call-iptables \
  net.ipv6.conf.all.forwarding net.ipv4.ip_forward \
  net.netfilter.nf_conntrack_max
```

## Grade your attempt

Run the check from your setup folder. Correct any failed items and try again.

```bash
bash q3 check
```

## References

- [Reference 1](https://mirantis.github.io/cri-dockerd/usage/using-with-kubernetes/)
- [Reference 2](https://man7.org/linux/man-pages/man5/sysctl.d.5.html)
