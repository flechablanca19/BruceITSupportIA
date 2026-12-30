# Memoria y ahorro de tokens — ampliación del stack

Fecha: **2026-12-30**. Se agregaron 19 repositorios adicionales a `repos/` (clonados superficialmente, ignorados por git). De ese lote se instalaron solo las herramientas orientadas a **memoria persistente, contexto de código y ahorro de tokens/costos**; el resto queda clonado para evaluación y no se instaló.

> Los clones viven en `repos/`, que está en `.gitignore`. Se reconstruyen con `./scripts/setup-extra.sh`. El detalle base del stack está en [INSTALACION.md](INSTALACION.md).

## 1. Instalado: memoria y ahorro de tokens

| Herramienta | Qué hace | Cómo ahorra | Estado local |
|---|---|---|---|
| **agentmemory** | Memoria persistente local para agentes de código; guarda decisiones, sesiones, lecciones y las recupera entre sesiones | Evita re-explicar contexto y re-derivar decisiones; recuperación por BM25 en modo keyless | Servidor en `http://127.0.0.1:3111`, viewer `http://127.0.0.1:3113`, servicio systemd `agentmemory.service` |
| **codebase-memory-mcp** | Grafo de conocimiento local del código vía MCP (17 herramientas): símbolos, llamadas, rutas, impacto | Consultas acotadas y paginadas en lugar de leer muchos archivos; índice persistente entre sesiones | Binario nativo 0.13.0 en `~/.local/bin/codebase-memory-mcp`; MCP registrado en OpenCode |
| **cost-xray** | Proxy local que captura el tráfico de Claude Code y atribuye tokens y dólares por sesión, MCP, herramienta y turno | Muestra qué parte del contexto cuesta más para recortarla | `cost-xray` 0.1.0 en `repos/cost-xray/.venv`; servicio systemd `cost-xray.service` en `:8788` (solo Claude Code) |
| **OmniRoute** | Gateway/router LLM compatible OpenAI con fallback entre proveedores y compresión de prompts (RTK + Caveman, 15–95% en cargas elegibles) | Comprime prompts y enruta a proveedores más baratos o gratuitos | CLI `omniroute` 3.8.56 instalado por npm; **no se deja corriendo** |

### Cómo quedó configurado

- **AgentMemory**
  - Paquetes npm globales: `@agentmemory/agentmemory` y `@agentmemory/mcp` (v0.9.40).
  - `.env` en `~/.agentmemory/.env`; datos en `~/.local/share/agentmemory/`; secreto local en `~/.agentmemory/`.
  - Servicio de usuario: `systemctl --user status agentmemory` (unidad en `~/.config/systemd/user/agentmemory.service`).
  - Arranca con `--tools core`: expone **9 herramientas MCP** (no las 54/48 completas) para no inflar el contexto de cada sesión.
  - Integración OpenCode: entrada `mcp.agentmemory` en `~/.config/opencode/opencode.json`, plugin `agentmemory-capture.ts` en `~/.config/opencode/plugins/` (22 hooks de auto-captura) y comandos `/recall` y `/remember` en `~/.config/opencode/commands/`.
  - Modo keyless: recuperación por BM25, sin embeddings ni LLM (no requiere claves ni genera costo).
- **codebase-memory-mcp**
  - Instalado con `repos/codebase-memory-mcp/install.sh --skip-config` y luego `codebase-memory-mcp install -y --clients=opencode`.
  - Entrada `mcp.codebase-memory-mcp` en `~/.config/opencode/opencode.json`, skill `codebase-memory`, tres subagentes (`codebase-memory`, `codebase-memory-scout`, `codebase-memory-auditor`) y plugin `cbm-augment.ts` en la configuración global de OpenCode.
  - Primer uso: pedir *"Index this project"* o ejecutar `codebase-memory-mcp cli index_repository`; el índice se guarda en la caché local del usuario.
- **cost-xray**
  - Instalado con `COST_XRAY_AGENTS=claude ./install.sh` desde `repos/cost-xray`.
  - Wrapper `claude()` y función `cx` agregados a `~/.bashrc`; datos y configuración en `~/.cost-xray/`.
  - En una terminal nueva: `claude` queda capturado; `cx` abre la TUI; `cx stop` pausa la captura; `CX_OFF=1 claude` ejecuta directo.
  - Solo soporta Claude Code y Codex: OpenCode no se captura con esta herramienta.
- **OmniRoute**
  - Instalado con `npm install -g omniroute` (v3.8.56).
  - Para usarlo: `omniroute` y abrir `http://localhost:20128`. **No se levantó** para no consumir RAM: su guía pide ~1 GB de heap para dashboard/chat liviano y 8 GB para un agente de código, muy por encima de FreeLLMAPI.
  - Requiere elegir proveedores cuyas condiciones y cuotas lo permitan; no usar datos de clientes con proveedores gratuitos.

### Verificación rápida

```bash
./scripts/verify-extra.sh
```

Chequea los 19 clones, los servicios de AgentMemory y cost-xray, los MCP de AgentMemory (9 herramientas) y codebase-memory-mcp (17 herramientas), y las versiones de `omniroute` y `cost-xray`.

Para reinstalar todo desde cero (clones + 4 herramientas):

```bash
./scripts/setup-extra.sh              # clones + herramientas de memoria/tokens
./scripts/setup-extra.sh --clones-only   # solo clonar los 19 repos
```

## 2. Repositorios agregados (19 únicos)

La lista original tenía duplicados (`redcat` y `Ultron` repetidos); se clonaron una sola vez.

| Repo | Origen | Licencia | Commit | Estado | Motivo |
|---|---|---|---|---|---|
| **agentmemory** | `rohitg00/agentmemory` | Apache-2.0 | `b97dc77` | **Instalado** | Memoria persistente para agentes |
| **codebase-memory-mcp** | `DeusData/codebase-memory-mcp` | MIT | `59ae66b` | **Instalado** | Grafo de código local vía MCP |
| **cost-xray** | `tigerless-labs/cost-xray` | MIT | `4f7bc86` | **Instalado** | Atribución de tokens y costos |
| **OmniRoute** | `cheaper-inference/OmniRoute` | MIT | `200888fc` | **Instalado** | Gateway con compresión de prompts |
| AnywhereMCP | `farrashaykar/AnywhereMCP` | MIT | `37d0c85` | Solo clonado | Gateway MCP remoto; no ahorra tokens por sí mismo |
| NeuroSploit | `JoasASantos/NeuroSploit` | MIT | `2fc76c6` | Solo clonado | Harness de pentesting en Rust; no es ahorro de tokens |
| IP-Link | `cedricbonhomme/IP-Link` | GPL | `14fe35a` | Solo clonado | Visualización de tráfico de red; sin relación con tokens |
| redcat | `aels/redcat` | MIT | `8f15bf1` | Solo clonado | Biblioteca de skills de pentesting; requiere autorización |
| spec-kit | `github/spec-kit` | MIT | `571736d` | Solo clonado | Desarrollo guiado por especificaciones; no ahorra tokens directo |
| sherlock-rs | `jonaylor89/sherlock-rs` | MIT | `547a07d` | Solo clonado | OSINT de usuarios; requiere Rust |
| DeskDive | `lymvista/DeskDive` | Apache-2.0 | `68349a8` | Solo clonado | Control de escritorio por MCP en Rust |
| ARTEX | `BaaRai/ARTEX` | AGPL-3.0 | `df49b7e` | Solo clonado | Pentesting autónomo en Go |
| Ultron | `AbuZar-Ansarii/Ultron` | Sin archivo LICENSE (badge MIT) | `1f16aa1` | Solo clonado | Asistente de escritorio por voz/HUD |
| Decepticon | `BitterSecurity/Decepticon` | Apache-2.0 | `6928957` | Solo clonado | Red-team agéntico sobre Docker Compose |
| hexstrike-ai | `0x4m4/hexstrike-ai` | MIT | `d689933` | Solo clonado | Framework MCP de pentesting |
| freefall | `walidboulanouar/freefall` | MIT | `548a009` | Solo clonado | Agente de voz/pantalla para escritorio |
| codx-cloud-engine | `codx-junior/codx-cloud-engine` | AGPL-3.0 | `feb390f` | Solo clonado | Motor cloud KVM (API tipo Hetzner) |
| vigil | `Vigil-SOC/vigil` | Apache-2.0 | `1210323` | Solo clonado | AI SOC agéntico |
| awesome-osint-arsenal | `rawfilejson/awesome-osint-arsenal` | MIT | `2c6475a` | Solo clonado | Recopilación/instaladores OSINT; no se ejecutó su `install.sh` |

> Los repos solo clonados pueden evaluarse más adelante; antes de instalar cualquiera de las herramientas ofensivas hay que aplicar las mismas reglas de autorización escrita y HITL de [SECURITY.md](../SECURITY.md) y [OPERACIONES.md](OPERACIONES.md).

## 3. Criterio de selección

Se instalaron las herramientas cuyo propósito explícito es **reducir lo que se envía al modelo o conservar contexto entre sesiones**:

- **agentmemory** → memoria a largo plazo sin repetir contexto.
- **codebase-memory-mcp** → consultas estructurales compactas en lugar de lecturas masivas de archivos.
- **cost-xray** → visibilidad del gasto de tokens para recortar contexto.
- **OmniRoute** → compresión de prompts y enrutamiento a opciones más económicas.

El resto son herramientas ofensivas, OSINT, de automatización de escritorio o de infraestructura cloud: no ahorran memoria/tokens y varias requieren runtimes pesados (Rust, Go, KVM) o instalación de decenas de herramientas del sistema, por lo que se dejaron solo clonadas.
