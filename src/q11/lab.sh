task() {
  cat <<'TASK'
- In namespace mariadb, request 250Mi with ReadWriteOnce in a PVC named mariadb.
- Bind it to the available PV. Update ~/mariadb-deployment.yaml to mount the claim for MariaDB, then apply your changes.
TASK
}
hints=(
  'Compare the PV storage class, access mode and capacity with the claim.'
  'An explicit empty storageClassName avoids the default. Connect volumeName, claimName and the mount.'
)
home=mariadb
requires='A disposable cluster with permission to create a hostPath PV.'
notice='Create a retained database volume'
restart='Use a fresh disposable node and folder. The retained database and claim were left intact.'
prepare() {
  absent pv mariadb-pv
  starter | supply "$HOME/mariadb-deployment.yaml"
  start | k create -f -
  od -An -N24 -tx1 /dev/urandom | tr -d ' \n\r' > "$tmp/password"
  [[ $(wc -c <"$tmp/password") -eq 48 ]] || die 'Could not create database credential'
  k -n mariadb create secret generic database-login --from-file="password=$tmp/password"
}
mount_check() {
  local mount claim
  mount=$(jp '{.spec.template.spec.containers[?(@.name=="mariadb")].volumeMounts[?(@.mountPath=="/var/lib/mysql")].name}' -n mariadb deploy mariadb)
  [[ -n $mount ]] || die 'Missing MariaDB data mount'
  claim=$(jp "{.spec.template.spec.volumes[?(@.name==\"$mount\")].persistentVolumeClaim.claimName}" -n mariadb deploy mariadb)
  expect "$claim" mariadb 'Claim mounted in database data directory'
}
saved_manifest() {
  local reference
  reference=$(k create --dry-run=client --validate=false -f "$HOME/mariadb-deployment.yaml" -o 'jsonpath={.metadata.name}/{.spec.template.spec.volumes[*].persistentVolumeClaim.claimName}')
  expect "$reference" mariadb/mariadb 'Saved Deployment and PVC'
}
grade() {
  item 'Edited ~/mariadb-deployment.yaml' saved_manifest
  item 'Retained PV and claim' field 'Retain/1Gi/mariadb/mariadb' \
    '{.spec.persistentVolumeReclaimPolicy}/{.spec.capacity.storage}/{.spec.claimRef.namespace}/{.spec.claimRef.name}' pv mariadb-pv
  item 'Classless RWO claim size' field '|ReadWriteOnce|250Mi' \
    '{.spec.storageClassName}|{.spec.accessModes[*]}|{.spec.resources.requests.storage}' -n mariadb pvc mariadb
  item 'Bound to the existing disk' field mariadb-pv/Bound '{.spec.volumeName}/{.status.phase}' -n mariadb pvc mariadb
  item 'Deployment ready' ready mariadb mariadb 1
  item 'Starter database image' field mariadb:11.4 '{.spec.template.spec.containers[?(@.name=="mariadb")].image}' -n mariadb deploy mariadb
  item 'Data directory uses mariadb' mount_check
  item 'Database healthy' k -n mariadb exec deploy/mariadb -- healthcheck.sh --connect --innodb_initialized
}
