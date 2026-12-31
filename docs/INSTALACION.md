# Instalación — Bruce IT Support IA

Fecha de instalación: **2026-12-30**. Entorno: Linux x86_64, Python 3.13, uv 0.13, Node 22, npm 10, Docker 29.

## 0. Instalación automatizada (recomendada)

Todo el stack se reproduce desde un clon del repositorio con:

```bash
cp .env.example .env    # completar claves cuando corresponda
./scripts/setup.sh      # clona repos, instala CLIs, agentes, skill, Terraform y FreeLLMAPI
```

`setup.sh` es idempotente: omite lo que ya está instalado. Opciones:

- `--skip-freellmapi`: no instalar/levantar el gateway de desarrollo (tampoco requiere Node).
- `--upgrade`: reinstala los CLIs con `uv tool install --force`.

Los directorios `repos/`, `.opencode/agents/` y `.opencode/skills/` se generan localmente y **no se versionan** en git. `opencode.json` invoca el MCP mediante `scripts/mcp-cve.sh`, que resuelve las rutas de forma relativa al workspace.

## 1. Repositorios clonados en `repos/`

| Repo | Origen | Commit instalado | Stack |
|---|---|---|---|
| markitdown | fork de `microsoft/markitdown` | `7482c09` | Python |
| agency-agents | `msitarzewski/agency-agents` (original) | `fd23acf` | Shell/Python |
| terraform-provider-openrouter | fork de `OpenRouterTeam` | `1bc482fd` | Go/Terraform |
| strix | fork de `usestrix/strix` | `a515620` | Python/Docker |
| cve-mcp-server | fork de `mukul975/cve-mcp-server` | `d666bac` | Python/FastMCP |
| security-audit-skill | fork de `cloudflare/security-audit-skill` | `c1c8a8c` | SKILL.md + JS |
| freellmapi | fork de `tashfeenahmed/freellmapi` | `eae1a403` (v0.16.15) | TypeScript/Node/Docker |
| SkillEvaluator | fork de `NVIDIA/SkillEvaluator` | `6e85d9b` | Python |

> Nota: el repo de agency-agents pedido era `flechablanca19/agency-agents`, que no existe; se clonó el original `msitarzewski/agency-agents`.

## 2. Componentes instalados y verificados

| Componente | Instalación | Versión | Verificación |
|---|---|---|---|
| **markitdown** | `uv tool install --force "./repos/markitdown/packages/markitdown[all]"` | 0.1.9 | HTML → Markdown OK |
| **strix** | `uv tool install --force strix-agent` | 1.8.1 | `strix --version` OK; Docker operativo |
| **skillevaluator** | `uv tool install --python 3.13 skillevaluator` | 1.5.0 | `quality-check` sobre skill security-audit: PASS |
| **terraform** | binario oficial en `~/.local/bin/terraform` | 1.17.3 | `terraform init` + `validate` OK |
| **terraform-provider-openrouter** | provider del registry `OpenRouterTeam/openrouter` 0.3.392 (vía `terraform init`) | 0.3.392 | `infra/terraform` válido |
| **agency-agents** | `./repos/agency-agents/scripts/install.sh --tool opencode --division engineering,security,product,design,project-management,finance,sales,research --no-interactive` | 117 agentes | archivos en `.opencode/agents/` |
| **security-audit-skill** | copiado a `.opencode/skills/security-audit/` | — | detectada por OpenCode + quality-check PASS |
| **cve-mcp-server** | venv Python 3.12 en `repos/cve-mcp-server/.venv` + `uv pip install -e .` + pin `mcp<2` | 0.2.0 (mcp 1.30.0) | JSON-RPC initialize + tools/list: **28 herramientas** |
| **freellmapi** | `npm ci` + `npm run build`; contenedor `docker compose up -d` | v0.16.15 | `http://127.0.0.1:3011/api/ping` → 200 |
| **MCP cve-mcp** | registrado en `opencode.json` (`mcp.servers.cve-mcp`) | — | probado por stdio (JSON-RPC) |

### Notas de instalación importantes

1. **cve-mcp-server y `mcp<2`**: el `pyproject.toml` pide `mcp[cli]>=1.7.0` sin tope; pip/uv instalaron `mcp 2.4.1`, donde `mcp.server.fastmcp` ya no existe. Se fijó `mcp<2` en el venv (`mcp 1.30.0`) y el servidor arrancó correctamente. Si se recrea el venv, ejecutar:
   ```bash
   cd repos/cve-mcp-server
   uv venv .venv --python 3.12
   uv pip install --python .venv/bin/python -e . "mcp<2"
   cp .env.example .env
   ```
2. **agency-agents**: OpenCode registra ~119 agentes (bug upstream `anomalyco/opencode#27988`); se instalaron 117 agentes de las divisiones núcleo para la startup (engineering, security, product, design, project-management, finance, sales, research). Las demás divisiones (marketing, paid-media, support, testing, specialized, etc.) siguen disponibles en `repos/agency-agents/` y se pueden instalar con `--division`. Para rehacer:
   ```bash
   rm -rf .opencode/agents
   ./repos/agency-agents/scripts/install.sh --tool opencode \
     --division engineering,security,product,design,project-management,finance,sales,research \
     --no-interactive
   ```
3. **strix**: existía una instalación previa en `~/.local/bin/strix` (symlink a `~/Escritorio/strix/.venv/bin/strix`, v1.8.0). El `uv tool install --force` la reemplazó por strix 1.8.1.
4. **freellmapi**: el puerto 3001 ya estaba ocupado por otro servicio del entorno; el contenedor se levantó en `127.0.0.1:3011` (variable `PORT=3011` en `repos/freellmapi/.env`, con `ENCRYPTION_KEY` generada localmente y `chmod 600`). Es **solo para desarrollo/experimentación** según su propio README.
5. **terraform**: `terraform init` en `infra/terraform` descargó el provider 0.3.392 y generó `.terraform/` (ignorado por git). No se requiere Go para usar el provider del registry. El lock file `.terraform.lock.hcl` sí se versiona.
6. **Repos clonados con `--depth 1`**: `setup.sh` usa clones superficiales para ahorrar espacio; para sincronizar con upstream alcanza con `git -C repos/<repo> pull --ff-only` o reclonar.

## 3. Secretos pendientes (copiar `.env.example` → `.env`)

| Variable | Uso | Dónde obtenerla |
|---|---|---|
| `OPENROUTER_API_KEY` | LLM de producción para agentes/strix | openrouter.ai → Keys |
| `OPENROUTER_MANAGEMENT_KEY` | Terraform (keys, guardrails, budgets) | openrouter.ai → Settings → Management keys (`sk-or-mgmt-...`) |
| `LLM_API_KEY` + `STRIX_LLM` | Strix pentesting | proveedor LLM (ej. OpenRouter) |
| `NVD_API_KEY`, `GITHUB_TOKEN`, etc. | cve-mcp-server (opcionales; sin ellas usa límites gratuitos) | nvd.nist.gov, github.com/settings/tokens |
| `NVIDIA_API_KEY` | SkillEvaluator Tier 2/3 (opcional) | build.nvidia.com |
| FreeLLMAPI | claves de proveedores gratuitos se cargan desde el dashboard `http://127.0.0.1:3011` | dashboard |

`.env` está en `.gitignore`; **nunca** commitear valores reales.

## 4. Verificación

```bash
./scripts/verify-install.sh
```

Chequea repos, CLIs, conversión markitdown, agentes/skills, quality-check, MCP cve-mcp por stdio, FreeLLMAPI ping (opcional: si no corre, avisa con `[WARN]` y no falla) y `terraform validate`.

Para validar la salud del **repositorio** (enlaces, JSON, SVG, YAML y ausencia de secretos):

```bash
python3 scripts/check-repo.py
python3 scripts/check-site.py   # landing publicada en docs/
python3 scripts/check-web.py    # paquete desplegable en web/
```

## 5. Estructura de configuración OpenCode

- `opencode.json` (V2): registra el MCP local `cve-mcp` (`mcp.servers.cve-mcp`) ejecutando `bash scripts/mcp-cve.sh` con `cwd: "."`; el wrapper hace `cd` a `repos/cve-mcp-server` y usa el Python del venv local.
- `.opencode/agents/`: 117 agentes subagentes de agency-agents (generados, ignorados por git).
- `.opencode/skills/security-audit/`: skill de auditoría copiada del repo (generada, ignorada por git).
- `infra/terraform/main.tf`: provider OpenRouter listo para agregar recursos; `.terraform.lock.hcl` se versiona para fijar el provider 0.3.392.

## 6. Ampliación 2026-12-30 — repos adicionales y memoria/tokens

Se agregaron 19 repositorios adicionales en `repos/` (clones superficiales, ignorados por git) y se instalaron las 4 herramientas de memoria/contexto/tokens. El detalle completo —qué hace cada una, puertos, servicios, configuración y los 19 repos con su estado— está en [MEMORIA_Y_TOKENS.md](MEMORIA_Y_TOKENS.md).

| Componente | Instalación | Versión | Verificación |
|---|---|---|---|
| **agentmemory** | `npm install -g @agentmemory/agentmemory@latest @agentmemory/mcp@latest`; servicio systemd de usuario con `--tools core` | 0.9.40 | `http://127.0.0.1:3111/agentmemory/livez` → ok; MCP expone 9 herramientas |
| **codebase-memory-mcp** | `bash repos/codebase-memory-mcp/install.sh --skip-config` + `codebase-memory-mcp install -y --clients=opencode` | 0.13.0 | MCP expone 17 herramientas |
| **cost-xray** | `COST_XRAY_AGENTS=claude ./install.sh` en `repos/cost-xray` | 0.1.0 | `cost-xray.service` activo en `:8788`; wrapper `claude()` y `cx` en `~/.bashrc` |
| **OmniRoute** | `npm install -g omniroute` | 3.8.56 | `omniroute --version` OK; no se inicia por defecto |

Automatización:

```bash
./scripts/setup-extra.sh                # clona los 19 repos e instala las 4 herramientas
./scripts/setup-extra.sh --clones-only  # solo clona
./scripts/verify-extra.sh               # healthcheck de la ampliación
```

> Nota: esta ampliación modifica la configuración **global** de OpenCode (`~/.config/opencode/opencode.json`, plugin, skill y subagentes); no se versiona en el repo. `cost-xray` agrega un wrapper de `claude` en `~/.bashrc`. Ambas cosas son idempotentes al re-ejecutar `setup-extra.sh`.
