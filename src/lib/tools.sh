# On a fresh Linux playground, offer a verified tool only if it is missing.
ensure_tool() {
  local name=$1 url sha file
  if command -v "$name" >/dev/null; then return; fi
  [[ $(uname -sm) == 'Linux x86_64' && -w /usr/local/bin ]] || die "Install $name first. $requires"
  case $name in
    kind)
      url=https://github.com/kubernetes-sigs/kind/releases/download/v0.30.0/kind-linux-amd64
      sha=517ab7fc89ddeed5fa65abf71530d90648d9638ef0c4cde22c2c11f8097b8889;;
    kubectl)
      url=https://dl.k8s.io/release/v1.34.0/bin/linux/amd64/kubectl
      sha=cfda68cba5848bc3b6c6135ae2f20ba2c78de20059f68789c090166d6abc3e2c;;
    helm)
      url=https://get.helm.sh/helm-v3.18.6-linux-amd64.tar.gz
      sha=3f43c0aa57243852dd542493a0f54f1396c0bc8ec7296bbb2c01e802010819ce;;
    *) die "Unknown tool $name";;
  esac
  need curl
  need sha256sum
  confirm "Install verified $name in /usr/local/bin on this disposable machine?"
  file=$tmp/$name
  curl -q -fsSL --retry 2 "$url" -o "$tmp/download"
  echo "$sha  $tmp/download" | sha256sum -c -
  if [[ $name == helm ]]; then
    tar -xzOf "$tmp/download" linux-amd64/helm > "$file"
  else
    mv "$tmp/download" "$file"
  fi
  [[ ! -e /usr/local/bin/$name && ! -L /usr/local/bin/$name ]] || die "Refusing to overwrite $name."
  install -m 755 "$file" /usr/local/bin/
  need "$name"
}
