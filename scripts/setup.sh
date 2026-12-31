#!/usr/bin/env bash
# =============================================================================
# Bruce IT Support IA · bootstrap reproducible del stack
# -----------------------------------------------------------------------------
# Clona los 8 repositorios, instala las herramientas, configura los 117
# agentes y la skill de auditoría, prepara Terraform y levanta FreeLLMAPI
# (solo desarrollo) salvo que se pase --skip-freellmapi.
#
# Uso:
#   ./scripts/setup.sh [--skip-freellmapi] [--upgrade]
#
# Requisitos: git, curl, python3, Docker (para strix y FreeLLMAPI) y Node/npm
# (solo si se configura FreeLLMAPI). uv y Terraform se instalan si faltan.
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
export PATH="$HOME/.local/bin:$PATH"

SKIP_FREELLMAPI=0
UPGRADE=0
for arg in "$@"; do
  case "$arg" in
    --skip-freellmapi) SKIP_FREELLMAPI=1 ;;
    --upgrade) UPGRADE=1 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Opción desconocida: $arg (usá --help)" >&2; exit 2 ;;
  esac
done

say()  { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '  \033[32m[ok]\033[0m %s\n' "$*"; }
skip() { printf '  \033[90m[skip]\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m[aviso]\033[0m %s\n' "$*"; }

# ---------------------------------------------------------------- prerequisitos
say "Verificando prerrequisitos"
missing=()
for cmd in git curl python3; do
  command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
if [ "$SKIP_FREELLMAPI" -eq 0 ]; then
  for cmd in node npm; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
  done
fi
if [ "${#missing[@]}" -gt 0 ]; then
  echo "Faltan comandos requeridos: ${missing[*]}" >&2
  exit 1
fi

if ! command -v uv >/dev/null 2>&1; then
  say "Instalando uv"
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi
ok "uv $(uv --version 2>/dev/null | head -n1)"

DOCKER_OK=0
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  DOCKER_OK=1
  ok "Docker operativo"
else
  warn "Docker no está disponible: strix no podrá ejecutar scans y FreeLLMAPI no se levantará"
fi

# ---------------------------------------------------------------------- repos
say "Clonando repositorios en repos/ (si faltan)"
mkdir -p repos

clone_repo() {
  local name="$1" url="$2"
  if [ -d "repos/$name/.git" ]; then
    skip "$name"
  else
    printf '  [clone] %s\n' "$name"
    git clone --depth 1 "$url" "repos/$name"
  fi
}

clone_repo markitdown                 https://github.com/flechablanca19/markitdown.git
clone_repo agency-agents              https://github.com/msitarzewski/agency-agents.git
clone_repo terraform-provider-openrouter https://github.com/flechablanca19/terraform-provider-openrouter.git
clone_repo strix                      https://github.com/flechablanca19/strix.git
clone_repo cve-mcp-server             https://github.com/flechablanca19/cve-mcp-server.git
clone_repo security-audit-skill       https://github.com/flechablanca19/security-audit-skill.git
clone_repo freellmapi                 https://github.com/flechablanca19/freellmapi.git
clone_repo SkillEvaluator             https://github.com/flechablanca19/SkillEvaluator.git

# ---------------------------------------------------------------------- CLIs
say "Instalando CLIs con uv"
if [ "$UPGRADE" -eq 1 ] || ! command -v markitdown >/dev/null 2>&1; then
  uv tool install --force "./repos/markitdown/packages/markitdown[all]" >/dev/null
  ok "markitdown $(markitdown --version 2>&1 | head -n1)"
else
  skip "markitdown $(markitdown --version 2>&1 | head -n1)"
fi

if [ "$UPGRADE" -eq 1 ] || ! command -v strix >/dev/null 2>&1; then
  uv tool install --force strix-agent >/dev/null
  ok "strix $(strix --version 2>&1 | head -n1)"
else
  skip "strix $(strix --version 2>&1 | head -n1)"
fi

if [ "$UPGRADE" -eq 1 ] || ! command -v skillevaluator >/dev/null 2>&1; then
  uv tool install --force --python 3.13 skillevaluator >/dev/null
  ok "skillevaluator $(skillevaluator --version 2>&1 | head -n1)"
else
  skip "skillevaluator $(skillevaluator --version 2>&1 | head -n1)"
fi

# ---------------------------------------------------------------------- cve-mcp
say "Configurando cve-mcp-server (Python 3.12 + mcp<2)"
if [ "$UPGRADE" -eq 1 ] || [ ! -x repos/cve-mcp-server/.venv/bin/python ]; then
  (
    cd repos/cve-mcp-server
    [ -d .venv ] || uv venv .venv --python 3.12
    # mcp 2.x eliminó mcp.server.fastmcp; el servidor requiere la serie 1.x.
    uv pip install --python .venv/bin/python -e . "mcp<2"
    [ -f .env ] || cp .env.example .env
  )
  ok "venv listo (mcp 1.x)"
else
  skip "venv de cve-mcp-server ya existe"
fi

# ------------------------------------------------------------------ agentes + skill
say "Instalando agentes y skill de auditoría"
mkdir -p .opencode/agents .opencode/skills/security-audit
agent_count="$(find .opencode/agents -maxdepth 1 -name '*.md' 2>/dev/null | wc -l)"
if [ "$agent_count" -eq 0 ]; then
  ./repos/agency-agents/scripts/install.sh --tool opencode \
    --division engineering,security,product,design,project-management,finance,sales,research \
    --no-interactive
fi
agent_count="$(find .opencode/agents -maxdepth 1 -name '*.md' 2>/dev/null | wc -l)"
ok "$agent_count agentes en .opencode/agents"
cp -R repos/security-audit-skill/skills/security-audit/. .opencode/skills/security-audit/
ok "skill security-audit copiada a .opencode/skills/security-audit"

# ---------------------------------------------------------------------- Terraform
say "Preparando Terraform + provider OpenRouter"
if [ "$UPGRADE" -eq 1 ] || ! command -v terraform >/dev/null 2>&1; then
  TF_VERSION="${TF_VERSION:-1.17.3}"
  os_name="$(uname -s | tr '[:upper:]' '[:lower:]')"
  case "$(uname -m)" in
    x86_64|amd64) tf_arch="amd64" ;;
    aarch64|arm64) tf_arch="arm64" ;;
    *) tf_arch="" ;;
  esac
  if [ -n "$tf_arch" ] && { [ "$os_name" = "linux" ] || [ "$os_name" = "darwin" ]; }; then
    tmp_tf="$(mktemp -d)"
    tf_url="https://releases.hashicorp.com/terraform/${TF_VERSION}/terraform_${TF_VERSION}_${os_name}_${tf_arch}.zip"
    curl -fsSL "$tf_url" -o "$tmp_tf/tf.zip"
    python3 -m zipfile -e "$tmp_tf/tf.zip" "$tmp_tf"
    install -m 0755 "$tmp_tf/terraform" "$HOME/.local/bin/terraform"
    rm -rf "$tmp_tf"
    ok "terraform $(terraform version | head -n1)"
  else
    warn "Sistema no soportado para descarga automática; instalá Terraform desde https://developer.hashicorp.com/terraform/install"
  fi
else
  skip "terraform $(terraform version | head -n1)"
fi

if command -v terraform >/dev/null 2>&1; then
  (cd infra/terraform && terraform init -backend=false -input=false -no-color >/dev/null && terraform validate -no-color)
  ok "infra/terraform válido"
fi

# ---------------------------------------------------------------------- entorno
if [ ! -f .env ]; then
  cp .env.example .env
  chmod 600 .env
  ok ".env creado desde .env.example (completar claves)"
else
  skip ".env ya existe"
fi

# ---------------------------------------------------------------------- FreeLLMAPI
if [ "$SKIP_FREELLMAPI" -eq 1 ]; then
  skip "FreeLLMAPI (--skip-freellmapi)"
elif [ "$DOCKER_OK" -eq 0 ]; then
  warn "FreeLLMAPI omitido: Docker no disponible"
else
  say "Configurando FreeLLMAPI (solo desarrollo · http://127.0.0.1:3011)"
  (
    cd repos/freellmapi
    if [ ! -f .env ]; then
      key="$(python3 -c 'import secrets; print(secrets.token_hex(32))')"
      printf 'ENCRYPTION_KEY=%s\nPORT=3011\n' "$key" > .env
      chmod 600 .env
    fi
    npm ci --no-audit --no-fund
    npm run build
    docker compose up -d
  )
  ok "FreeLLMAPI levantado en 127.0.0.1:3011"
fi

# ---------------------------------------------------------------------- verificación
chmod +x scripts/*.sh
say "Verificación del stack"
if ./scripts/verify-install.sh; then
  printf '\n\033[1;32mStack listo.\033[0m Completá .env con tus claves y empezá a operar.\n'
else
  warn "La verificación terminó con fallos — revisá la salida de arriba."
  exit 1
fi
