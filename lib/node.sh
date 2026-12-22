# Only Q03 runs on a Linux host. No automatic reboot.
pkg=cri-dockerd_0.4.3.3-0.ubuntu-jammy_amd64.deb
node_guard() {
  [[ -d /run/systemd/system && $(uname -m) == x86_64 ]] &&
    grep -q '^ID=ubuntu$' /etc/os-release && grep -q '^VERSION_ID="22.04"$' /etc/os-release ||
    die 'Use a disposable Ubuntu 22.04 AMD64 VM with systemd and Docker for Q03.'
}
verify_package() {
  local hash=1a46ef750d772adb54917c6dd4f00d74d29957a0294452cc9c4d22e2ef5b7c6d
  echo "$hash  $dir/$pkg" | sha256sum -c -
  expect "$(dpkg-deb -f "$dir/$pkg" Package)" cri-dockerd 'Pinned package name'
}
stage_node() {
  [[ ! -s $dir/boot-before.txt ]] || die 'Initial boot already recorded. Resume the same exercise.'
  systemctl is-active --quiet docker || die 'Start Docker Engine first'
  if [[ ! -e $dir/$pkg ]]; then
    curl -q -fsSL "https://github.com/Mirantis/cri-dockerd/releases/download/v0.4.3/$pkg" -o "$tmp/package.deb"
    cp "$tmp/package.deb" "$dir/$pkg"
  fi
  verify_package
  cat /proc/sys/kernel/random/boot_id > "$dir/boot-before.txt"
}
install_node() {
  [[ -s $dir/boot-before.txt ]] || die 'Run setup first.'
  verify_package
  [[ ! -e /etc/modules-load.d/harbor.conf && ! -e /etc/sysctl.d/99-harbor.conf ]] ||
    die 'An existing Harbor host file was found. Review the guide before proceeding.'
  echo 'This installs the package and changes kernel settings on this VM.'
  read -r -p 'Type LAB to confirm this is a disposable VM: ' reply
  [[ $reply == LAB ]] || die 'Cancelled'
  sudo dpkg -i "$dir/$pkg"
  sudo systemctl enable --now cri-docker.service
  sudo modprobe br_netfilter
  sudo modprobe nf_conntrack
  printf '%s\n' br_netfilter nf_conntrack | sudo tee /etc/modules-load.d/harbor.conf
  sudo install -m 644 "$dir/harbor.conf" /etc/sysctl.d/99-harbor.conf
  sudo sysctl -p /etc/sysctl.d/99-harbor.conf
  echo 'Reboot this lab VM yourself before running the checker.'
}
grade_node() {
  local boot=$1 conf=$2 info key value line
  info=$(dpkg-query -s cri-dockerd)
  [[ "$info" == *'Status: install ok installed'* && "$info" == *'Version: 0.4.3~3-0~ubuntu-jammy'* ]] || die 'Pinned cri-dockerd package missing'
  expect "$(systemctl is-enabled cri-docker.service)" enabled 'Service enabled'
  expect "$(systemctl is-active cri-docker.service)" active 'Service active'
  [[ -s $dir/boot-before.txt && -n "$boot" && "$boot" != "$(<"$dir/boot-before.txt")" ]] || die 'Need a real reboot since setup'
  ok 'Boot ID changed'
  [[ -r "$conf" ]] || die 'Missing persistent sysctl file'
  for line in net.bridge.bridge-nf-call-iptables=1 net.ipv6.conf.all.forwarding=1 net.ipv4.ip_forward=1 net.netfilter.nf_conntrack_max=196608; do
    key=${line%=*}; value=${line#*=}
    tr -d ' \t\r' < "$conf" | grep -Fx "$line" >/dev/null || die "Missing persistent $key"
    expect "$(sysctl -n "$key")" "$value" "Persistent and live $key"
  done
}
check_3() { grade_node "$(cat /proc/sys/kernel/random/boot_id)" /etc/sysctl.d/99-harbor.conf; }

