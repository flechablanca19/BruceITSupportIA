#!/usr/bin/env bash
# =============================================================================
# Bruce IT Support IA · ampliación del stack (memoria y ahorro de tokens)
# -----------------------------------------------------------------------------
# Clona 19 repositorios adicionales en repos/ e instala solo las herramientas
# de memoria/contexto/tokens: agentmemory, codebase-memory-mcp, cost-xray y
# OmniRoute. El resto queda clonado para evaluación, sin instalar.
#
# Uso:
#   ./scripts/setup-extra.sh [--clones-only] [--upgrade]
#
# Opciones:
#   --clones-only   solo clona los 19 repos (no instala herramientas)
#   --upgrade       reinstala/actualiza las herramientas instaladas
#
# Requisitos: git, curl, python3, Node/npm (agentmemory y OmniRoute), systemd
# de usuario (servicios de agentmemory y cost-xray). Ver docs/MEMORIA_Y_TOKENS.md
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
export PATH="$HOME/.local/bin:$PATH"

CLONES_ONLY=0
UPGRADE=0
for arg in "$@"; do
  case "$arg" in
    --clones-only) CLONES_ONLY=1 ;;
    --upgrade) UPGRADE=1 ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "Opción desconocida: $arg (usá --help)" >&2; exit 2 ;;
  esac
done

say()  { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '  \033[32m[ok]\033[0m %s\n' "$*"; }
skip() { printf '  \033[90m[skip]\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m[aviso]\033[0m %s\n' "$*"; }

command -v git >/dev/null 2>&1 || { echo "Falta git" >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "Falta python3" >&2; exit 1; }

# ---------------------------------------------------------------------- clones
say "Clonando 19 repositorios adicionales en repos/ (si faltan)"
mkdir -p repos

EXTRA_REPOS=(
  "AnywhereMCP|https://github.com/farrashaykar/AnywhereMCP.git"
  "NeuroSploit|https://github.com/JoasASantos/NeuroSploit.git"
  "IP-Link|https://github.com/cedricbonhomme/IP-Link.git"
  "redcat|https://github.com/aels/redcat.git"
  "spec-kit|https://github.com/github/spec-kit.git"
  "sherlock-rs|https://github.com/jonaylor89/sherlock-rs.git"
  "cost-xray|https://github.com/tigerless-labs/cost-xray.git"
  "agentmemory|https://github.com/rohitg00/agentmemory.git"
  "DeskDive|https://github.com/lymvista/DeskDive.git"
  "ARTEX|https://github.com/BaaRai/ARTEX.git"
  "Ultron|https://github.com/AbuZar-Ansarii/Ultron.git"
  "codebase-memory-mcp|https://github.com/DeusData/codebase-memory-mcp.git"
  "OmniRoute|https://github.com/cheaper-inference/OmniRoute.git"
  "Decepticon|https://github.com/BitterSecurity/Decepticon.git"
  "hexstrike-ai|https://github.com/0x4m4/hexstrike-ai.git"
  "freefall|https://github.com/walidboulanouar/freefall.git"
  "codx-cloud-engine|https://github.com/codx-junior/codx-cloud-engine.git"
  "vigil|https://github.com/Vigil-SOC/vigil.git"
  "awesome-osint-arsenal|https://github.com/rawfilejson/awesome-osint-arsenal.git"
)

for item in "${EXTRA_REPOS[@]}"; do
  name="${item%%|*}"
  url="${item#*|}"
  if [ -d "repos/$name/.git" ]; then
    skip "$name"
  else
    printf '  [clone] %s\n' "$name"
    git clone --depth 1 -q "$url" "repos/$name"
  fi
done
ok "19 repositorios presentes en repos/ (ignorados por git)"

if [ "$CLONES_ONLY" -eq 1 ]; then
  printf '\nSolo clones solicitados (--clones-only). No se instalaron herramientas.\n'
  exit 0
fi

NODE_OK=0
if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then
  NODE_OK=1
  ok "Node $(node -v) / npm $(npm -v)"
else
  warn "Node/npm no disponibles: se omiten agentmemory y OmniRoute"
fi

HAS_SYSTEMD=0
if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
  HAS_SYSTEMD=1
fi

# ---------------------------------------------------------------- agentmemory
if [ "$NODE_OK" -eq 1 ]; then
  say "Instalando agentmemory (memoria persistente local)"
  if [ "$UPGRADE" -eq 1 ] || ! command -v agentmemory >/dev/null 2>&1; then
    npm install -g --no-audit --no-fund @agentmemory/agentmemory@latest @agentmemory/mcp@latest >/dev/null
  fi
  ok "agentmemory $(agentmemory --version 2>/dev/null | head -n1)"
  agentmemory init >/dev/null 2>&1 || true

  UNIT_DIR="$HOME/.config/systemd/user"
  UNIT="$UNIT_DIR/agentmemory.service"
  if [ "$HAS_SYSTEMD" -eq 1 ]; then
    if [ "$UPGRADE" -eq 1 ] || [ ! -f "$UNIT" ]; then
      mkdir -p "$UNIT_DIR"
      NODE_DIR="$(dirname "$(command -v node)")"
      AM_BIN="$(command -v agentmemory)"
      cat > "$UNIT" <<EOF
[Unit]
Description=AgentMemory local memory server for coding agents (core tools)
After=network.target

[Service]
Type=oneshot
RemainAfterExit=yes
Environment=CI=1
Environment=III_TELEMETRY_ENABLED=false
Environment=AGENTMEMORY_TOOLS=core
Environment=PATH=$NODE_DIR:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin
ExecStart=$AM_BIN --tools core
ExecStop=$AM_BIN stop
TimeoutStartSec=180

[Install]
WantedBy=default.target
EOF
      ok "unidad systemd escrita en $UNIT"
    fi
    systemctl --user daemon-reload
    systemctl --user enable agentmemory.service >/dev/null 2>&1 || true
    systemctl --user restart agentmemory.service
    ok "agentmemory.service activo (--tools core, 9 herramientas MCP)"
  else
    warn "systemd de usuario no disponible; iniciar manualmente con: agentmemory --tools core"
  fi

  # Plugin OpenCode (auto-captura) + comandos /recall y /remember
  OC_DIR="$HOME/.config/opencode"
  if [ -d "$OC_DIR" ] && [ -d repos/agentmemory/plugin/opencode ]; then
    mkdir -p "$OC_DIR/plugins" "$OC_DIR/commands"
    cp repos/agentmemory/plugin/opencode/agentmemory-capture.ts "$OC_DIR/plugins/"
    cp repos/agentmemory/plugin/opencode/commands/recall.md repos/agentmemory/plugin/opencode/commands/remember.md "$OC_DIR/commands/"
    ok "plugin de OpenCode y comandos /recall y /remember copiados"
    if [ -f "$OC_DIR/opencode.json" ] && ! python3 - "$OC_DIR/opencode.json" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
sys.exit(0 if "agentmemory" in d.get("mcp", {}) else 1)
PY
    then
      CI=1 agentmemory connect opencode >/dev/null 2>&1 || warn "no se pudo ejecutar agentmemory connect opencode"
      ok "MCP agentmemory agregado a ~/.config/opencode/opencode.json"
    else
      skip "MCP agentmemory ya configurado en OpenCode"
    fi
  else
    warn "OpenCode no detectado en ~/.config/opencode; se omite la integración"
  fi
fi

# ---------------------------------------------------------- codebase-memory-mcp
say "Instalando codebase-memory-mcp (grafo de código local vía MCP)"
if [ "$UPGRADE" -eq 1 ] || ! command -v codebase-memory-mcp >/dev/null 2>&1; then
  bash repos/codebase-memory-mcp/install.sh --skip-config >/dev/null
fi
ok "codebase-memory-mcp $(codebase-memory-mcp --version 2>/dev/null | head -n1)"
if [ -d "$HOME/.config/opencode" ] && [ -f "$HOME/.config/opencode/opencode.json" ]; then
  if ! python3 - "$HOME/.config/opencode/opencode.json" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
sys.exit(0 if "codebase-memory-mcp" in d.get("mcp", {}) else 1)
PY
  then
    codebase-memory-mcp install -y --clients=opencode >/dev/null 2>&1 || warn "no se pudo configurar codebase-memory-mcp en OpenCode"
    ok "MCP codebase-memory-mcp, skill, subagentes y plugin agregados a OpenCode"
  else
    skip "MCP codebase-memory-mcp ya configurado en OpenCode"
  fi
else
  warn "OpenCode no detectado en ~/.config/opencode; se omite la integración"
fi

# -------------------------------------------------------------------- cost-xray
say "Instalando cost-xray (atribución de tokens y costos para Claude Code)"
if [ "$UPGRADE" -eq 1 ] || [ ! -f "$HOME/.cost-xray/repo" ] || [ ! -x repos/cost-xray/.venv/bin/python ]; then
  if (cd repos/cost-xray && COST_XRAY_AGENTS="${COST_XRAY_AGENTS:-claude}" CI=1 ./install.sh >/dev/null); then
    ok "cost-xray instalado (servicio cost-xray.service, wrapper claude() y comando cx)"
  else
    warn "la instalación completa de cost-xray falló; se puede reintentar con: (cd repos/cost-xray && ./install.sh)"
  fi
else
  skip "cost-xray ya instalado"
fi

# -------------------------------------------------------------------- OmniRoute
if [ "$NODE_OK" -eq 1 ]; then
  say "Instalando OmniRoute (gateway con compresión de prompts)"
  if [ "$UPGRADE" -eq 1 ] || ! command -v omniroute >/dev/null 2>&1; then
    npm install -g --no-audit --no-fund omniroute >/dev/null
  fi
  ok "omniroute $(omniroute --version 2>/dev/null | head -n1) — no se inicia automáticamente (requiere ~2 GB+ de RAM)"
fi

# ---------------------------------------------------------------- verificación
if [ -x scripts/verify-extra.sh ]; then
  say "Verificación de la ampliación"
  if ./scripts/verify-extra.sh; then
    printf '\n\033[1;32mAmpliación lista.\033[0m Ver docs/MEMORIA_Y_TOKENS.md para uso y límites.\n'
  else
    warn "La verificación terminó con fallos — revisá la salida de arriba."
    exit 1
  fi
fi
