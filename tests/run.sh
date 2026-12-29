#!/usr/bin/env bash
# Test from a clean folder with no real cluster, downloaded packages or sudo.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
VERIFY=1 bash src/build.sh
for script in src/*.sh src/*/*.sh tests/*.sh; do bash -n "$script"; done
bash tests/node.sh

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
export PATH="$work:$PATH"
cat >kubectl <<'MOCK'
#!/usr/bin/env bash
set -eu
echo "$*" >> calls
case $* in
  'config current-context') echo playground;;
  *'get namespace autoscale '*) cat uid;;
  *'get namespace default '*) cat uid;;
  *'create -f -') cat > starter; echo test-id > uid;;
  *'rollout status deploy/apache-server'*) exit 0;;
  *'get hpa apache-server '*) cat row;;
  *'get ingress web '*) echo 'ingress/web';;
  *) echo "Unexpected kubectl call $*" >&2; exit 1;;
esac
MOCK
chmod +x kubectl
# Exact starter namespaces, including the labs that reuse built-in namespaces.
namespaces=('' autoscale sound-repeater '' relative-fawn '' '' '' spline-reticulator priority argocd mariadb '' 'frontend backend' '' nginx-static)
# Check the public assignments independently of the manifests and answer keys.
requirements=(
  ''
  'apache-server autoscale 1–4 50% 30-second'
  'echo sound-repeater echoserver-service 8080 http://example.org/echo 200'
  'cri-dockerd_0.4.3.3-0.ubuntu-jammy_amd64.deb net.ipv6.conf.all.forwarding=1 net.netfilter.nf_conntrack_max=131072 net.bridge.bridge-nf-call-iptables=1 net.ipv4.ip_forward=1'
  'relative-fawn WordPress init limits'
  'synergy-leverager sidecar busybox:stable /var/log/synergy-leverager.log -n+1'
  'v0.26.1/kube-flannel.yml v3.32.0/manifests/tigera-operator.yaml NetworkPolicy'
  'local-path rancher.io/local-path WaitForFirstConsumer PersistentVolumeClaims'
  'spline-reticulator front-end front-end-svc nginx 80/TCP NodePort'
  'high-priority busybox-logger priority preempt'
  'argocd argo 7.7.3 ~/argo-helm.yaml CRD'
  'mariadb 250Mi ReadWriteOnce ~/mariadb-deployment.yaml'
  'web-gateway web-route https://gateway.web.k8s.local'
  'frontend backend ~/netpol'
  'cert-manager ~/resources.yaml spec.subject ~/subject.yaml'
  'nginx-static nginx-config TLSv1.3 --tls-max 1.2 https://web.k8s.local'
)
for i in {1..15}; do
  printf -v src '%s/src/q%02d' "$root" "$i"
  actual=''
  if [[ -f $src/start.yaml ]]; then
    actual=$(awk '/^kind: Namespace$/{ns=1} ns && /^  name:/{print $2; ns=0}' "$src/start.yaml" | paste -sd' ' -)
  fi
  [[ $actual == "${namespaces[i]}" ]] || { echo "Q$i unexpected namespaces: $actual"; exit 1; }
  q=q$i
  paste=$(bash "$root/src/build.sh" --paste "$i")
  [[ $paste == *" && bash $q setup" ]]
  # Decode exactly as the playground would, stopping before cluster setup.
  bash -c "${paste% && bash*}"
  cmp "$q" "$root/$q"
  grep -Fq "wget -nv -O $q https://raw.githubusercontent.com/Hemant5harma/cka-practice-labs/main/$q && bash $q setup" "$root/README.md"
  task=$(bash "$q")
  for term in ${requirements[i]}; do
    [[ $task == *"$term"* ]] || { echo "$q is missing $term"; exit 1; }
  done
  [[ $task == *"bash $q check"* && $task == "$(bash "$q" --q)" && $task == "$(bash "$q" --question)" ]]
  [[ $(bash "$q" help) == "$(bash "$q" --h)" ]]
  [[ $(bash "$q" hint) == "$(bash "$q" hint 1)" && $(bash "$q" hint) != "$(bash "$q" hint 2)" ]]
  guide=$(bash "$q" solution)
  [[ $guide == *"bash $q check"* && $guide == "$(bash "$q" --so)" && $guide == "$(bash "$q" --solution)" ]]
  if bash "$q" solve 2>/dev/null || bash "$q" hint 3 2>/dev/null || bash "$q" bad 2>/dev/null; then exit 1; fi
  echo "PASS $q standalone commands"
done
for i in 3 6 11; do bash "q$i" reset >/dev/null; done
[[ ! -e calls && ! -d q01 && ! -d lab13 ]]

# Check state, grading and safety through the student-facing entry point.
: > uid
bash q1 --s > output
cmp starter "$root/src/q01/start.yaml"
[[ $(cat q01/.practice-uid) == test-id ]]
bash q1 setup > output
grep -q 'Keeping your current attempt' output
[[ $(grep -c 'create -f -' calls) == 1 ]]
echo 'apache-server|apps/v1/Deployment/apache-server|1|3|Resource/cpu/Utilization/70%|30|True/0' > row
if bash q1 --c > output; then exit 1; fi
grep -q '4/6 (67%)' output
grep -q 'expected 4, found 3' output
grep -q 'expected 50%, found 70%' output
echo 'apache-server|apps/v1/Deployment/apache-server|1|4|Resource/cpu/Utilization/50%|30|True/0' > row
bash q1 check > output
grep -q '6/6 (100%)' output
if bash q1 reset <<< n > output 2>&1; then exit 1; fi
echo other > uid
for action in reset check setup; do
  if bash q1 "$action" <<< y > output 2>&1; then exit 1; fi
done
mkdir lab12
cp uid lab12/.practice-uid
if bash q12 cutover >output 2>&1; then exit 1; fi
grep -q 'TRY AGAIN' output
if grep -q ' delete ' calls; then exit 1; fi
if compgen -G '.harbor.*' >/dev/null; then exit 1; fi
echo 'PASS setup, resume, partial credit, reset protections and failed cutover'
