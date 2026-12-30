#!/usr/bin/env bash
# Levanta FreeLLMAPI (solo desarrollo) en 127.0.0.1:3011.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../repos/freellmapi"
if [ ! -f .env ]; then
  printf 'ENCRYPTION_KEY=%s\nPORT=3011\n' "$(node -e 'console.log(require("crypto").randomBytes(32).toString("hex"))')" > .env
  chmod 600 .env
  echo "Creado .env con ENCRYPTION_KEY nueva (no commitear)."
fi
docker compose up -d
sleep 3
curl -sS -m 5 http://127.0.0.1:3011/api/ping && echo
