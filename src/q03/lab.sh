pkg=cri-dockerd_0.4.3.3-0.ubuntu-jammy_amd64.deb
task() {
  cat <<'TASK'
- Use dpkg to install ~/cri-dockerd_0.4.3.3-0.ubuntu-jammy_amd64.deb.
- Make cri-docker start at boot and run it now.
- Set these four parameters in the running kernel and persist them across restarts:
  net.bridge.bridge-nf-call-iptables=1
  net.ipv6.conf.all.forwarding=1
  net.ipv4.ip_forward=1
  net.netfilter.nf_conntrack_max=131072
TASK
}
hints=(
  'Check both the enabled and active state of cri-docker.service.'
  'Check which kernel modules expose the sysctls. Use sysctl.d for persistent settings.'
)
requires='Disposable Ubuntu amd64 VM with Docker, systemd, dpkg and root access.'
restart='Start a fresh Ubuntu playground. The running services and host settings were left intact.'
node_guard() {
  [[ -d /run/systemd/system && $(uname -m) == x86_64 ]] && grep -q '^ID=ubuntu$' /etc/os-release ||
    die "$requires"
}
verify_package() {
  local hash=1a46ef750d772adb54917c6dd4f00d74d29957a0294452cc9c4d22e2ef5b7c6d
  echo "$hash  $HOME/$pkg" | sha256sum -c -
  expect "$(dpkg-deb -f "$HOME/$pkg" Package)" cri-dockerd 'Pinned package name'
}
prepare() {
  local tool
  for tool in curl sha256sum dpkg dpkg-deb dpkg-query systemctl sysctl iptables; do need "$tool"; done
  systemctl is-active --quiet docker || die 'Start Docker on the disposable Ubuntu VM first.'
  materials
  [[ ! -L $HOME/$pkg && ! -L $dir/boot-before.txt ]] || die 'Unexpected symlink in the VM lab.'
  if [[ ! -e $HOME/$pkg ]]; then
    curl -q -fsSL --retry 2 "https://github.com/Mirantis/cri-dockerd/releases/download/v0.4.3/$pkg" -o "$tmp/package.deb"
    (set -C; cat "$tmp/package.deb" > "$HOME/$pkg")
  fi
  verify_package
  if [[ ! -s $dir/boot-before.txt ]]; then cat /proc/sys/kernel/random/boot_id > "$dir/boot-before.txt"; fi
  echo "Package ready at $HOME/$pkg. Setup did not install it or change the host."
}
package_check() {
  local info
  info=$(dpkg-query -W -f='${Status} ${Version}' cri-dockerd)
  [[ $info =~ ^install\ ok\ installed\ (0:)?0\.4\.3~3-0~ubuntu-jammy$ ]] || die 'Install the supplied cri-dockerd package.'
}
service_state() {
  local state
  state=$(systemctl "$1" cri-docker.service) || :
  expect "$state" "$2" 'cri-docker.service'
}
saved_settings() {
  local f
  if command -v systemd-analyze >/dev/null; then
    systemd-analyze cat-config sysctl.d
  else
    for f in /etc/sysctl.d/*.conf; do if [[ -f $f ]]; then cat "$f"; fi; done
  fi
  if [[ -f /etc/sysctl.conf && ! -L /etc/sysctl.d/99-sysctl.conf ]]; then cat /etc/sysctl.conf; fi
}
persistent() {
  local value
  value=$(awk -F= -v key="$1" '
    {sub(/[;#].*/, ""); gsub(/[[:space:]]/, ""); sub(/^-/,""); gsub("/",".",$1)}
    $1==key {last=$2} END{print last}' "$conf")
  expect "$value" "$2" "Saved $1"
}
live_setting() {
  local value
  value=$(sysctl -n "$1")
  expect "$value" "$2" "$1"
}
grade() {
  local conf=${1:-$tmp/settings} line
  if (( ! $# )); then saved_settings > "$conf"; fi
  item 'Supplied package installed' package_check
  item 'Service enabled at boot' service_state is-enabled enabled
  item 'Service running' service_state is-active active
  for line in net.bridge.bridge-nf-call-iptables=1 net.ipv6.conf.all.forwarding=1 net.ipv4.ip_forward=1 net.netfilter.nf_conntrack_max=131072; do
    item "Live ${line%=*}" live_setting "${line%=*}" "${line#*=}"
    item "Saved ${line%=*}" persistent "${line%=*}" "${line#*=}"
  done
  if [[ -s $dir/boot-before.txt && $(<"$dir/boot-before.txt") != "$(< /proc/sys/kernel/random/boot_id)" ]]; then
    echo 'Boot ID changed since setup.'
  else
    echo 'Checked persistence files. A real reboot has not been observed.'
  fi
}
