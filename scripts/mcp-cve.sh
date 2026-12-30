#!/usr/bin/env bash
# Lanza cve-mcp-server por stdio usando el venv local del workspace.
# Lo invoca OpenCode según opencode.json (mcp.servers.cve-mcp).
# Preparar el venv con: ./scripts/setup.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT/repos/cve-mcp-server"
PYTHON="$SERVER_DIR/.venv/bin/python"

if [ ! -x "$PYTHON" ]; then
  echo "cve-mcp: falta el venv en $SERVER_DIR/.venv — ejecutá ./scripts/setup.sh" >&2
  exit 1
fi

cd "$SERVER_DIR"
exec "$PYTHON" -m cve_mcp.server
