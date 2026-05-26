#!/usr/bin/env bash
# Fallback: certificat TLS self-signed (openssl). Brave poate afișa „Not secure”.
# Pentru certificat local de încredere folosește: bash scripts/generate_dev_tls_mkcert.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
D="$ROOT/data/tls"
mkdir -p "$D"
KEY="$D/dev.key"
CRT="$D/dev.crt"
if [[ -f "$KEY" || -f "$CRT" ]]; then
  echo "Există deja $KEY sau $CRT. Șterge-le sau redenumește-le, apoi rulează din nou." >&2
  exit 1
fi
TMP="$(mktemp)"
cleanup() { rm -f "$TMP"; }
trap cleanup EXIT
cat >"$TMP" <<'EOF'
[ req ]
default_bits       = 2048
distinguished_name = req_dn
x509_extensions    = v3_req
prompt             = no

[ req_dn ]
CN = localhost

[ v3_req ]
subjectAltName = @alt_names
basicConstraints = CA:FALSE
keyUsage = digitalSignature, keyEncipherment

[ alt_names ]
DNS.1 = localhost
IP.1 = 127.0.0.1
EOF
openssl req -x509 -newkey rsa:2048 -sha256 -days 825 -nodes \
  -keyout "$KEY" -out "$CRT" -config "$TMP" -extensions v3_req
chmod 600 "$KEY"
echo "Creat:"
echo "  $KEY"
echo "  $CRT"
echo ""
echo "Pornește serverul:  bash scripts/run_dev.sh"
echo "Deschide în browser: https://127.0.0.1:8090/ (redirecționează la UI; JSON la GET /meta)"
