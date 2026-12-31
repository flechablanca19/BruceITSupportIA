#!/usr/bin/env bash
# =============================================================================
# Bruce IT Support IA · verificación de la ampliación (memoria y ahorro de tokens)
# -----------------------------------------------------------------------------
# Chequea los 19 repos adicionales y las 4 herramientas instaladas:
# agentmemory, codebase-memory-mcp, cost-xray y OmniRoute.
# Uso: ./scripts/verify-extra.sh
# =============================================================================
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
export PATH="$HOME/.local/bin:$PATH"

pass=0; fail=0; warn=0
ok()   { printf '  [OK]   %s\n' "$*"; pass=$((pass+1)); }
bad()  { printf '  [FAIL] %s\n' "$*"; fail=$((fail+1)); }
warn() { printf '  [WARN] %s\n' "$*"; warn=$((warn+1)); }
head_() { printf '\n== %s ==\n' "$*"; }

mcp_tools() {
  # $1 = comando del servidor MCP; imprime la cantidad de herramientas listadas
  printf '%s\n' \
    '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"verify","version":"1.0"}}}' \
    '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
    '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' \
  | timeout 45 "$@" 2>/dev/null \
  | python3 -c '
import sys, json
for line in sys.stdin:
    line = line.strip()
    if not line.startswith("{"):
        continue
    try:
        msg = json.loads(line)
    except Exception:
        continue
    if msg.get("id") == 2:
        print(len(msg.get("result", {}).get("tools", [])))
        break
' 2>/dev/null
}

head_ "Repositorios adicionales en repos/"
EXTRA_NAMES=(AnywhereMCP NeuroSploit IP-Link redcat spec-kit sherlock-rs cost-xray agentmemory DeskDive ARTEX Ultron codebase-memory-mcp OmniRoute Decepticon hexstrike-ai freefall codx-cloud-engine vigil awesome-osint-arsenal)
missing_repos=0
for name in "${EXTRA_NAMES[@]}"; do
  if [ -d "repos/$name/.git" ]; then
    :
  else
    missing_repos=$((missing_repos+1))
    bad "falta repos/$name (ejecutá ./scripts/setup-extra.sh --clones-only)"
  fi
done
if [ "$missing_repos" -eq 0 ]; then
  ok "19/19 repositorios presentes"
fi

head_ "AgentMemory (memoria local, puerto 3111)"
if command -v agentmemory >/dev/null 2>&1; then
  ok "CLI agentmemory $(agentmemory --version 2>/dev/null | head -n1)"
else
  bad "agentmemory no está instalado"
fi
live="$(curl -sS -m 5 http://127.0.0.1:3111/agentmemory/livez 2>/dev/null || true)"
if printf '%s' "$live" | grep -q '"status":"ok"'; then
  ok "servidor AgentMemory responde en 127.0.0.1:3111 (status ok)"
else
  bad "AgentMemory no responde en 127.0.0.1:3111 (levantar con: systemctl --user start agentmemory)"
fi
viewer="$(curl -sS -m 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:3113/ 2>/dev/null || true)"
if [ "$viewer" = "200" ]; then
  ok "viewer AgentMemory responde en 127.0.0.1:3113"
else
  warn "viewer AgentMemory no responde en 127.0.0.1:3113 (HTTP ${viewer:-none})"
fi
if command -v agentmemory >/dev/null 2>&1; then
  n="$(mcp_tools npx -y @agentmemory/mcp)"
  if [ -n "$n" ] && [ "$n" -gt 0 ] 2>/dev/null; then
    ok "MCP agentmemory expone $n herramientas (perfil core)"
  else
    bad "MCP agentmemory no devolvió herramientas"
  fi
fi
if [ -f "$HOME/.config/opencode/plugins/agentmemory-capture.ts" ]; then
  ok "plugin de auto-captura instalado en OpenCode"
else
  warn "plugin agentmemory-capture.ts no encontrado en ~/.config/opencode/plugins/"
fi

head_ "codebase-memory-mcp (grafo de código local)"
if command -v codebase-memory-mcp >/dev/null 2>&1; then
  ok "binario $(codebase-memory-mcp --version 2>/dev/null | head -n1)"
  n="$(mcp_tools codebase-memory-mcp)"
  if [ -n "$n" ] && [ "$n" -gt 0 ] 2>/dev/null; then
    ok "MCP codebase-memory-mcp expone $n herramientas"
  else
    bad "MCP codebase-memory-mcp no devolvió herramientas"
  fi
else
  bad "codebase-memory-mcp no está instalado"
fi

head_ "OpenCode (configuración global de MCP)"
if [ -f "$HOME/.config/opencode/opencode.json" ]; then
  if python3 - <<'PY'
import json, os, sys
p = os.path.expanduser("~/.config/opencode/opencode.json")
d = json.load(open(p))
mcp = d.get("mcp", {})
sys.exit(0 if "agentmemory" in mcp and "codebase-memory-mcp" in mcp else 1)
PY
  then
    ok "MCP agentmemory y codebase-memory-mcp registrados en ~/.config/opencode/opencode.json"
  else
    bad "faltan entradas MCP en ~/.config/opencode/opencode.json (ver docs/MEMORIA_Y_TOKENS.md)"
  fi
else
  warn "no existe ~/.config/opencode/opencode.json"
fi

head_ "cost-xray (tokens y costos de Claude Code)"
if [ -f "$HOME/.cost-xray/repo" ] && [ -x repos/cost-xray/.venv/bin/python ]; then
  ok "cost-xray instalado (datos en ~/.cost-xray)"
else
  bad "cost-xray no está instalado"
fi
if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
  if systemctl --user is-active --quiet cost-xray.service; then
    ok "cost-xray.service activo en :$(cat "$HOME/.cost-xray/port" 2>/dev/null || echo '?')"
  else
    warn "cost-xray.service detenido (iniciar con: systemctl --user start cost-xray.service)"
  fi
else
  warn "systemd de usuario no disponible; cost-xray requiere modo manual"
fi

head_ "OmniRoute (gateway con compresión de prompts)"
if command -v omniroute >/dev/null 2>&1; then
  ok "CLI omniroute $(omniroute --version 2>/dev/null | head -n1) — no se inicia por defecto"
else
  bad "omniroute no está instalado"
fi

printf '\nResultado: %d OK, %d WARN, %d FAIL\n' "$pass" "$warn" "$fail"
[ "$fail" -eq 0 ]
