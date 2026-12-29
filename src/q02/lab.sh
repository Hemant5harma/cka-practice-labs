task() {
  cat <<'TASK'
- Publish http://example.org/echo and verify an HTTP 200 response.
- In sound-repeater, route Ingress echo to echoserver-service on Service port 8080.
TASK
}
hints=(
  'Compare the Service port with its targetPort before writing the rule.'
  'Use the Service port. Test the Host header through the Traefik Service.'
)
home=sound-repeater
requires='Kubernetes with Helm and curl. Setup uses Traefik.'
tools='helm curl'
notice='Install Traefik if missing'
prepare() {
  edge_setup
  start | k create -f -
}
wait_starter() { rollout sound-repeater echoserver; lab_host example.org kube-system cka-ingress; }
reset_lab() { k -n sound-repeater delete ingress echo --ignore-not-found; }
test_route() {
  need curl
  forward kube-system cka-ingress 80
  http_probe "http://127.0.0.1:$local_port/echo" echo-ok -H 'Host: example.org'
}
grade() {
  local -a resource=(-n sound-repeater ingress echo)
  item 'Host' field example.org '{.spec.rules[*].host}' "${resource[@]}"
  item 'Path' field /echo '{.spec.rules[*].http.paths[*].path}' "${resource[@]}"
  item 'Service and port' field echoserver-service/8080 '{range .spec.rules[*].http.paths[*]}{.backend.service.name}/{.backend.service.port.number}{end}' "${resource[@]}"
  item 'HTTP 200 from the echo backend' test_route
}
