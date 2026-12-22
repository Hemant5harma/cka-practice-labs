# Reference solutions are separate from the grader.
solve_question() {
  local base highest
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
      k create priorityclass harbor-expedite --value="$((highest-1))" --global-default=false
      k -n dispatch patch deployment courier --patch-file "$dir/patch.yaml"
      return;;
    10)
      need helm
      h repo add argo "$argo_url"
      local args=(--namespace bridge --version 7.7.3 --set crds.install=false)
      h template captain argo/argo-cd "${args[@]}" > "$tmp/rendered.yaml"
      [[ -s "$tmp/rendered.yaml" ]] || die 'Empty Helm output'
      if grep -Eq '^kind: CustomResourceDefinition[[:space:]]*$' "$tmp/rendered.yaml"; then die 'Unexpected CRDs in output'; fi
      cp "$tmp/rendered.yaml" "$dir/rendered.yaml"
      h install captain argo/argo-cd "${args[@]}"
      return;;
    13) stock_traffic allow; k create -f "$dir/indigo.yaml"; return;;
    14)
      export_table > "$tmp/definitions"
      k explain certificate.spec.subject --api-version=cert-manager.io/v1 > "$tmp/subject"
      cp "$tmp/definitions" "$dir/definitions.txt"
      cp "$tmp/subject" "$dir/subject.txt"
      return;;
    15)
      jp '{.data.nginx\.conf}' -n customs cm gate-config > "$tmp/old.conf"
      grep -Fq 'ssl_protocols TLSv1.2 TLSv1.3;' "$tmp/old.conf" || die 'Expected starting protocol list missing'
      sed 's/ssl_protocols TLSv1\.2 TLSv1\.3;/ssl_protocols TLSv1.3;/' "$tmp/old.conf" > "$tmp/nginx.conf"
      k -n customs create configmap gate-config --from-file="$tmp/nginx.conf" --dry-run=client -o yaml |
        k -n customs apply -f -
      k -n customs rollout restart deploy/checkpoint
      return;;
  esac
  if [[ -f "$dir/answer.yaml" ]]; then k create -f "$dir/answer.yaml"; fi
  case "$n" in
    4) k -n press patch deployment bulletin --patch-file "$dir/patch.yaml";;
    5) k -n ledger patch deployment recorder --patch-file "$dir/patch.yaml";;
    7) k annotate sc standard storageclass.kubernetes.io/is-default-class=false --overwrite;;
    8) k -n lobby patch deployment kiosk --patch-file "$dir/patch.yaml";;
    12) echo 'Wait for Envoy, then run bash lab.sh cutover 12. This tests the new route before retiring dock.';;
  esac
}

