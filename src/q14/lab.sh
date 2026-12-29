task() {
  cat <<'TASK'
- Verify the cert-manager controller, webhook and CA injector are ready.
- Save the default kubectl table for all main and ACME cert-manager CRDs, including its header, to ~/resources.yaml. Use no output-format flag.
- Save the full help text for Certificate spec.subject to ~/subject.yaml.
TASK
}
hints=(
  'The ACME group has a different suffix. Preserve the header and complete rows.'
  'Use kubectl explain on the nested field with an explicit API version.'
)
export_table() {
  k get crd | awk 'NR==1 || $1 ~ /^[^.]+\.(acme\.)?cert-manager\.io$/'
}

home=cert-manager
shared=true
requires='A Kubernetes cluster with cert-manager or permission to install it.'
notice='Install cert-manager if missing'
components=(cert-manager cert-manager-webhook cert-manager-cainjector)
prepare() {
  fresh_output "$HOME/resources.yaml"
  fresh_output "$HOME/subject.yaml"
  if [[ -z $uid ]]; then
    k create -f https://github.com/cert-manager/cert-manager/releases/download/v1.19.1/cert-manager.yaml
  fi
}
wait_starter() {
  local dep
  for dep in "${components[@]}"; do rollout cert-manager "$dep"; done
}
reset_lab() {
  local f
  for f in "$HOME/resources.yaml" "$HOME/subject.yaml"; do
    if [[ -f $f ]]; then mv "$f" "$f.$$.bak"; fi
  done
}
normalize() { awk 'NF {$1=$1;print}' "$1"; }
compare_file() {
  local file=$1
  [[ -s $HOME/$file ]] || die "Missing or empty $HOME/$file"
  if [[ $file == resources.yaml ]]; then
    export_table > "$tmp/export"
    [[ $(wc -l < "$tmp/export") -ge 7 ]] || die 'Incomplete cert-manager CRDs on the cluster'
  else
    k explain certificate.spec.subject --api-version=cert-manager.io/v1 > "$tmp/export"
  fi
  normalize "$HOME/$file" > "$tmp/saved"
  normalize "$tmp/export" > "$tmp/current"
  diff -q "$tmp/saved" "$tmp/current" >/dev/null || die "$file differs from the current kubectl output. Check the header, rows and API version."
}
grade() {
  local dep
  for dep in "${components[@]}"; do item "$dep ready" ready cert-manager "$dep"; done
  item 'CRD table with header' compare_file resources.yaml
  item 'Certificate subject documentation' compare_file subject.yaml
}
