#!/usr/bin/env bash
# Instructor-only reference changes on a prepared disposable lab.
set -euo pipefail
[[ $# == 1 && $1 =~ ^([1-9]|1[0-5])$ ]] || { echo 'Usage: bash src/solve.sh NUMBER'; exit 2; }
root=$(cd "$(dirname "$0")/.." && pwd)
printf -v source_dir '%s/src/q%02d' "$root" "$1"
source "$root/q$1"
install_node() {
  [[ -s $dir/boot-before.txt ]] || die 'Run setup first.'
  verify_package
  [[ ! -e /etc/modules-load.d/cka.conf && ! -e /etc/sysctl.d/99-cka.conf ]] ||
    die 'An existing CKA host file was found. Review the guide before proceeding.'
  echo 'This installs the package and changes kernel settings on this VM.'
  read -r -p 'Type LAB to confirm this is a disposable VM: ' reply
  [[ $reply == LAB ]] || die 'Cancelled'
  sudo dpkg -i "$HOME/$pkg"
  sudo systemctl enable --now cri-docker.service
  sudo modprobe br_netfilter
  sudo modprobe nf_conntrack
  printf '%s\n' br_netfilter nf_conntrack | sudo tee /etc/modules-load.d/cka.conf
  sudo install -m 644 "$source_dir/settings.conf" /etc/sysctl.d/99-cka.conf
  sudo sysctl -p /etc/sysctl.d/99-cka.conf
  echo 'Run bash q3 check now. If the VM supports reconnecting, check again after reboot.'
}
# Reference solutions are separate from the grader.
solve() {
  local base highest
  if (( n != 3 )); then confirm "Apply the reference answer for Q$n to $ctx?"; fi
  case "$n" in
    3) install_node; return;;
    6)
      base=https://raw.githubusercontent.com/projectcalico/calico/v3.32.0/manifests
      absent ds kindnet -n kube-system
      absent namespace tigera-operator
      k create -f "$base/operator-crds.yaml"
      k wait --for=condition=Established crd/installations.operator.tigera.io --timeout=90s
      k create -f "$base/tigera-operator.yaml"
      k -n tigera-operator rollout status deploy/tigera-operator --timeout=300s
      k create -f "$base/custom-resources.yaml"
      return;;
    9)
      highest=$(highest_priority)
      k create priorityclass high-priority --value="$((highest-1))" --global-default=false
      k -n priority patch deployment busybox-logger --patch-file "$source_dir/patch.yaml"
      return;;
    10)
      need helm
      h repo add argo "$argo_url"
      local args=(--namespace argocd --version 7.7.3 --set crds.install=false)
      h template argocd argo/argo-cd "${args[@]}" > "$tmp/rendered.yaml"
      [[ -s "$tmp/rendered.yaml" ]] || die 'Empty Helm output'
      if grep -Eq '^kind: CustomResourceDefinition[[:space:]]*$' "$tmp/rendered.yaml"; then die 'Unexpected CRDs in output'; fi
      cp "$tmp/rendered.yaml" "$HOME/argo-helm.yaml"
      h install argocd argo/argo-cd "${args[@]}"
      return;;
    11)
      sed -i 's/claimName: FILL-ME/claimName: mariadb/' "$HOME/mariadb-deployment.yaml"
      k create -f "$source_dir/answer.yaml"
      k create -f "$HOME/mariadb-deployment.yaml"
      return;;
    13) backend_traffic allow; k create -f "$HOME/netpol/indigo.yaml"; return;;
    14)
      export_table > "$tmp/definitions"
      k explain certificate.spec.subject --api-version=cert-manager.io/v1 > "$tmp/subject"
      cp "$tmp/definitions" "$HOME/resources.yaml"
      cp "$tmp/subject" "$HOME/subject.yaml"
      return;;
    15)
      jp '{.data.nginx\.conf}' -n nginx-static cm nginx-config > "$tmp/old.conf"
      grep -Fq 'ssl_protocols TLSv1.2 TLSv1.3;' "$tmp/old.conf" || die 'Expected starting protocol list missing'
      sed 's/ssl_protocols TLSv1\.2 TLSv1\.3;/ssl_protocols TLSv1.3;/' "$tmp/old.conf" > "$tmp/nginx.conf"
      k -n nginx-static create configmap nginx-config --from-file="$tmp/nginx.conf" --dry-run=client -o yaml |
        k -n nginx-static apply -f -
      k -n nginx-static rollout restart deploy/nginx-static
      return;;
  esac
  if [[ -f "$source_dir/answer.yaml" ]]; then k create -f "$source_dir/answer.yaml"; fi
  case "$n" in
    4)
      local node cpu memory
      read -r node cpu memory < "$dir/budget"
      k -n relative-fawn set resources deploy/wordpress --requests="cpu=$((cpu*8/30))m,memory=$((memory*8/30))Mi";;
    5) k -n default patch deployment synergy-leverager --patch-file "$source_dir/patch.yaml";;
    7) while read -r sc; do
         k annotate sc "$sc" storageclass.kubernetes.io/is-default-class=false --overwrite
       done < "$dir/defaults";;
    8) k -n spline-reticulator patch deployment front-end --patch-file "$source_dir/patch.yaml";;
    12) echo 'Wait for the route, then run bash q12 cutover. This tests the new route before retiring web.';;
  esac
}


main solve
