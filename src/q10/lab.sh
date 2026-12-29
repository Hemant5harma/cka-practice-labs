task() {
  cat <<'TASK'
- The argocd namespace is ready and Argo CD’s CRDs are preinstalled. Register the official chart repository as argo.
- Render chart argo-cd 7.7.3 for release argocd into ~/argo-helm.yaml.
- Install that release with identical options. Neither the saved file nor the release should contain CRD definitions.
TASK
}
hints=(
  'Inspect the pinned chart values for its CRD switch.'
  'Reuse one array of options for template and install. Check both manifests for CRDs.'
)
home=argocd
requires='Helm and room for Argo CD. Keep the rendered file private.'
notice='Install the three Argo CD CRDs'
tools=helm
argo_url=https://argoproj.github.io/argo-helm
prepare() {
  local x
  fresh_output "$HOME/argo-helm.yaml"
  # Extract whole CRD documents only from this pinned chart's Helm stream.
  h template argocd argo-cd --repo "$argo_url" --namespace argocd --version 7.7.3 |
    awk 'function flush() {if (crd) {print "---"; printf "%s",doc; count++} doc=""; crd=0}
         /^---[[:space:]]*$/ {flush(); next}
         /^kind: CustomResourceDefinition[[:space:]]*$/ {crd=1}
         {doc=doc $0 "\n"} END {flush(); if(count!=3) exit 1}' >"$tmp/crds.yaml"
  for x in applications applicationsets appprojects; do absent crd "$x.argoproj.io"; done
  k create -f "$tmp/crds.yaml"
  k wait --for=condition=Established --timeout=90s -f "$tmp/crds.yaml"
  start | k create -f -
}
reset_lab() {
  local release
  release=$(h list -n argocd --all --filter '^argocd$' -q)
  if [[ $release == argocd ]]; then h uninstall argocd -n argocd; fi
  if [[ -f $HOME/argo-helm.yaml ]]; then mv "$HOME/argo-helm.yaml" "$HOME/argo-helm.yaml.$$.bak"; fi
}
# Compare manifest identities with kubectl's YAML reader. Omit Helm hook jobs.
inventory() {
  local format
  format='{{if eq .kind "CustomResourceDefinition"}}UNEXPECTED-CRD{{"\n"}}{{else}}{{if not (and .metadata.annotations (index .metadata.annotations "helm.sh/hook"))}}{{.kind}}/{{or .metadata.namespace "argocd"}}/{{.metadata.name}}{{"\n"}}{{end}}{{end}}'
  k create --dry-run=client --validate=false -n argocd -f "$1" -o "go-template=$format" | sort
}
repository() {
  h repo list | awk -v url="$argo_url" '$1=="argo" && ($2==url || $2==url"/"){ok=1} END{exit !ok}' || die 'Missing official argo repository'
}
release() {
  h list -n argocd --deployed --filter '^argocd$' | awk '$1=="argocd" && $2=="argocd" && /argo-cd-7[.]7[.]3[[:space:]]/{ok=1} END{exit !ok}' || die 'Expected argocd with argo-cd-7.7.3 deployed in argocd'
}
values() {
  h get values argocd -n argocd -o yaml | awk '/^[^ ]/ {crds=($0 ~ /^crds:[[:space:]]*$/)} crds && /^  install: false[[:space:]]*$/ {off=1} END{exit !off}' || die 'Expected crds.install=false in Helm values'
}
match_inventory() {
  [[ -s ~/argo-helm.yaml ]] || die 'Missing ~/argo-helm.yaml'
  h get manifest argocd -n argocd > "$tmp/live.yaml"
  inventory ~/argo-helm.yaml > "$tmp/render"
  inventory "$tmp/live.yaml" > "$tmp/live"
  if grep -q 'UNEXPECTED-CRD' "$tmp/live" "$tmp/render"; then die 'CRDs present in rendered or installed resources'; fi
  [[ $(wc -l < "$tmp/render") -gt 10 ]] || die 'Incomplete rendered inventory'
  diff -u "$tmp/live" "$tmp/render" || die 'Rendered inventory differs from the release'
}
grade() {
  local x
  need helm
  item 'Official argo repository' repository
  item 'Pinned argocd release' release
  item 'CRD installation disabled' values
  item 'Rendered and deployed inventories match without CRDs' match_inventory
  for x in applications applicationsets appprojects; do
    item "$x CRD retained" k get crd "$x.argoproj.io" -o name
  done
  item 'Argo CD server ready' ready argocd argocd-server
}
