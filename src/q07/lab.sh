task() {
  cat <<'TASK'
- Add StorageClass local-path for the installed rancher.io/local-path provisioner.
- Explicitly select WaitForFirstConsumer and make local-path the default.
- Leave existing Deployments and PersistentVolumeClaims untouched.
TASK
}
hints=(
  'Inspect the current default annotation and the provisioner name.'
  'Set volumeBindingMode when creating the class. Check which other classes are marked default.'
)
home=kube-system
shared=true
requires='Kubernetes with storage administration rights. Setup supplies a missing provisioner.'
notice='Check the provisioner and install it if missing'
defaults() {
  gt '{{range .items}}{{$name := .metadata.name}}{{with .metadata.annotations}}{{if or (eq (index . "storageclass.kubernetes.io/is-default-class") "true") (eq (index . "storageclass.beta.kubernetes.io/is-default-class") "true")}}{{$name}}{{"\n"}}{{end}}{{end}}{{end}}' sc
}
baseline() {
  k get deployment,pvc -A -o 'go-template={{range .items}}{{.metadata.uid}} {{.metadata.generation}} {{.metadata.namespace}}/{{.metadata.name}}{{"\n"}}{{end}}' | sort
}
prepare() {
  local ns
  absent sc local-path
  ns=$(jp '{.items[*].metadata.namespace}' deploy -A --field-selector metadata.name=local-path-provisioner)
  if [[ -z $ns ]]; then
    need curl
    curl -q -fsSL https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.32/deploy/local-path-storage.yaml -o "$tmp/path.yaml"
    echo "1389a68e17a3035b7be0fdada9a9ecc7063cc2e5fee88fcbf9bfd87c0e30a38c  $tmp/path.yaml" | sha256sum -c -
    # Supply the controller only. The student creates the StorageClass.
    awk 'BEGIN{RS="\n---\n"} !/kind: (Namespace|StorageClass)\n/{gsub(/local-path-storage/,"kube-system"); print "---"; print}' "$tmp/path.yaml" | k create -f -
    ns=kube-system
  fi
  rollout "$ns" local-path-provisioner
  defaults > "$dir/defaults"
  baseline > "$dir/existing"
}
reset_lab() {
  local sc
  field '' '{range .items[?(@.spec.storageClassName=="local-path")]}{.metadata.name}{end}' pvc -A
  while read -r sc; do
    k annotate sc "$sc" storageclass.kubernetes.io/is-default-class=true --overwrite
  done < "$dir/defaults"
  k delete sc local-path --ignore-not-found
}
only_default() {
  local names
  names=$(defaults)
  expect "$names" local-path 'Default StorageClass'
}
unchanged() {
  baseline > "$tmp/current"
  comm -23 "$dir/existing" "$tmp/current" > "$tmp/changed"
  [[ ! -s $tmp/changed ]] || { cat "$tmp/changed"; die 'An existing Deployment or PVC changed or was removed.'; }
}
grade() {
  item 'Provisioner' field rancher.io/local-path '{.provisioner}' sc local-path
  item 'Delayed binding' field WaitForFirstConsumer '{.volumeBindingMode}' sc local-path
  item 'Default StorageClass' only_default
  item 'Existing Deployments and claims preserved' unchanged
}
