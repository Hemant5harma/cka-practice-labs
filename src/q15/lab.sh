task() {
  cat <<'TASK'
- In namespace nginx-static, Deployment nginx-static reads its NGINX settings from ConfigMap nginx-config.
- Restrict NGINX to TLSv1.3. Restart, recreate or scale the workload as needed to load your edit.
- This request must fail during TLS negotiation:
  curl --tls-max 1.2 https://web.k8s.local
TASK
}
hints=(
  'Compare the ConfigMap with the configuration loaded by nginx.'
  'A subPath mount needs a fresh Pod. Force each TLS version separately when testing.'
)
home=nginx-static
requires='Kubernetes with OpenSSL and TLS 1.3 capable curl.'
tools='openssl curl'
prepare() {
  start | k create -f -
  new_certificate nginx-static web.k8s.local nginx-static-tls
}
wait_starter() { rollout nginx-static nginx-static; lab_host web.k8s.local nginx-static nginx-static; }
reset_lab() {
  k -n nginx-static delete cm nginx-config --ignore-not-found
  restore_deployment nginx-static
}
protocols() {
  local list
  list=$(jp '{.data.nginx\.conf}' -n nginx-static cm nginx-config | awk '$1=="ssl_protocols" {$1=$1;print}')
  expect "$list" 'ssl_protocols TLSv1.3;' 'ConfigMap permits TLS 1.3 only'
}
tls13() {
  local url
  cert nginx-static
  forward nginx-static nginx-static 443
  url="https://web.k8s.local:$local_port/"
  local -a options=(--cacert "$tmp/lab.crt" --resolve "web.k8s.local:$local_port:127.0.0.1")
  http_probe "$url" tls-ok "${options[@]}" --tlsv1.3 --tls-max 1.3
}
tls12() {
  cert nginx-static
  forward nginx-static nginx-static 443
  # Windows curl may return a generic Schannel error. Read the actual server alert.
  if openssl s_client -connect "127.0.0.1:$local_port" -servername web.k8s.local \
      -tls1_2 -CAfile "$tmp/lab.crt" -verify_return_error </dev/null >"$tmp/tls" 2>&1; then
    die 'TLS 1.2 was accepted'
  else
    grep -Eiq 'alert protocol version|alert number 70|protocol.version.alert' "$tmp/tls" ||
      { cat "$tmp/tls" >&2; die 'Expected a TLS protocol alert, not an unrelated curl failure.'; }
    ok 'TLS 1.2 rejected specifically by protocol version'
  fi
}
grade() {
  need openssl
  need curl
  item 'NGINX protocol list' protocols
  item 'NGINX ready' ready nginx-static nginx-static
  item 'Verified TLS 1.3 response' tls13
  item 'TLS 1.2 rejected by protocol alert' tls12
}
