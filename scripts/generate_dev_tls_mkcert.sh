#!/usr/bin/env bash
# Certificat TLS local de încredere pentru https://127.0.0.1:8090 (Brave/Chrome fără „Not secure”).
# Necesită mkcert: https://github.com/FiloSottile/mkcert
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
D="$ROOT/data/tls"
KEY="$D/dev.key"
CRT="$D/dev.crt"

if ! command -v mkcert >/dev/null 2>&1; then
  echo "Lipsește mkcert. macOS: brew install mkcert nss" >&2
  echo "Apoi o dată (CA locală în keychain / trust store): mkcert -install" >&2
  exit 1
fi

mkdir -p "$D"
if [[ -f "$KEY" || -f "$CRT" ]]; then
  echo "Există deja $KEY sau $CRT. Șterge-le sau redenumește-le, apoi rulează din nou." >&2
  exit 1
fi

mkcert -cert-file "$CRT" -key-file "$KEY" localhost 127.0.0.1 ::1
chmod 600 "$KEY"
echo "Creat (mkcert, de încredere după «mkcert -install»):"
echo "  $KEY"
echo "  $CRT"
echo ""
echo "Pornește serverul:  bash scripts/run_dev.sh"
echo "Deschide:           https://127.0.0.1:8090/"
