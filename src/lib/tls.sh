new_certificate() {
  local space=$1 host=$2 secret=$3
  openssl req -x509 -nodes -newkey rsa:2048 -days 7 -keyout "$tmp/key" -out "$tmp/crt" \
    -subj "/CN=$host" -addext "subjectAltName=DNS:$host" 2>"$tmp/cert.log" ||
    { cat "$tmp/cert.log" >&2; die 'Certificate generation failed'; }
  k -n "$space" create secret tls "$secret" --key "$tmp/key" --cert "$tmp/crt"
}
