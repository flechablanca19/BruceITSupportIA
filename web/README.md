# Bruce IT Support IA

**Ciberseguridad y soporte IT de nivel enterprise para empresas y estudios profesionales:** auditorías verificadas y Ciber-Soporte mensual operados por agentes IA + supervisión humana.

**Precios a solicitud:** [Solicitar propuesta y precios ↗](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose)

---

## 🚀 Estado actual

- **Commit:** `787a449` — versión limpia y squashed (sin commits PYME/precios antiguos)
- **CI:** ✅ `Calidad del repositorio` pasando en todos los pushes
- **Sin PYME/SMB:** Zero menciones en tracked files ni en historia de Git
- **Precios:** `PRECIOS.local.md` (local, ignorado por git) — se comparten a solicitud por issue
- **Topics:** `ai-agents, business, cybersecurity, it-support, latam, mcp, opencode, openrouter, security-audit, spain, terraform`

---

## ¿Qué vendemos?

Bruce IT Support IA es una agencia de ciberseguridad y soporte IT operada por **agentes de IA** y supervisada por un humano responsable (HITL) en decisiones críticas. Encontramos y corregimos riesgos reales en aplicaciones, infraestructura y operación diaria de **empresas y estudios profesionales hispanohablantes** — con evidencia verificada, entregables claros y presupuesto a medida.

> **No publicamos precios en el repositorio.** Cada alcance se cotiza según activos, criticidad y plazos. [Solicitá la lista de precios o una propuesta →](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose)

---

## Servicios

| Servicio | Para quién | Qué incluye | Plazo |
|---|---|---|---|
| **Auditoría Express** | Empresas y estudios que necesitan saber si su app es segura | Revisión estática, CVEs del stack, top riesgos y fixes priorizados | 1–2 semanas |
| **Auditoría Completa** | Apps con datos sensibles o clientes enterprise | 6 fases de auditoría, pentest en staging, verificación independiente y re-test | 3–4 semanas |
| **Ciber-Soporte** *(suscripción)* | Empresas sin equipo IT/seguridad interno | Monitorización CVE, alertas EPSS/KEV, soporte N1/N2, parches e informe mensual | Mensual |
| **Evaluación de Agentes IA** | Empresas que automatizan con agentes | QA de calidad, seguridad, solapamiento e impacto con SkillEvaluator | 1–2 semanas |
| **Taller IA segura** | Dirección y equipos | Alfabetización en IA y seguridad con demo práctica | 1 día |

> **¿No sabés qué necesitás?** [Pedí un diagnóstico](#programa-piloto) sin costo y te recomendamos el alcance mínimo suficiente.

---

## Programa piloto

Estamos abriendo **3 cupos piloto** para empresas y estudios profesionales que quieran una primera **Auditoría Express** con condiciones preferenciales a consultar, a cambio de feedback y un caso de éxito anonimizado.

- **Solicitar diagnóstico:** [abrí un issue con el formulario guiado](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose). Es público, así que no incluyas información confidencial.
- **Consulta privada o NDA:** escribile a [@flechablanca19](https://github.com/flechablanca19) por GitHub.

---

## Cómo trabajamos

1. **Diagnóstico** — llamada de 30 min y mini-scan pasivo de documentación y stack.
2. **Propuesta y autorización** — SOW, NDA y carta de autorización firmados antes de tocar cualquier sistema.
3. **Ejecución con agentes** — auditoría en 6 fases, pentest en staging y enriquecimiento CVE.
4. **Verificación y QA** — validación adversarial, verificador independiente y revisión humana.
5. **Entrega** — informes ejecutivo y técnico, plan de remediación priorizado y sesión de cierre.
6. **Acompañamiento** — Ciber-Soporte mensual con monitorización continua y re-test de fixes.

---

## Arquitectura

Construimos sobre herramientas open source y servicios con uso comercial permitido (MIT / Apache-2.0). Versiones exactas, comandos y notas de reproducción en [docs/INSTALACION.md](https://github.com/flechablanca19/BruceITSupportIA/blob/main/docs/INSTALACION.md).

| Componente | Rol en la operación |
|---|---|
| [OpenCode](https://opencode.ai) | Orquestador de agentes, skills, permisos y MCP |
| [agency-agents](https://github.com/msitarzewski/agency-agents) | 117 subagentes especializados en 8 departamentos |
| [security-audit-skill](https://github.com/cloudflare/security-audit-skill) | Workflow de auditoría en 6 fases con validación adversarial |
| [Strix](https://github.com/usestrix/strix) | Pentesting autónomo en sandbox Docker (solo con autorización) |
| [cve-mcp-server](https://github.com/mukul975/cve-mcp-server) | 28 herramientas de inteligencia CVE vía MCP |
| [markitdown](https://github.com/microsoft/markitdown) | Conversión de PDFs, Office, HTML y documentos a Markdown |
| [SkillEvaluator](https://github.com/NVIDIA/SkillEvaluator) | QA de calidad, seguridad e impacto de skills y agentes |
| [Terraform + OpenRouter](https://github.com/OpenRouterTeam/terraform-provider-openrouter) | Keys, guardrails, workspaces y presupuestos como código |
| [FreeLLMAPI](https://github.com/tashfeenahmed/freellmapi) | Gateway LLM solo para desarrollo local (nunca producción) |

---

## Seguridad y ética

- **Autorización escrita obligatoria** para cualquier prueba activa (pentest, escaneo, explotación controlada), con alcance, objetivos y ventana horaria definidos.
- **Human in the Loop** en contratos, autorizaciones, cambios críticos, gastos y entregas.
- **Datos de clientes solo en producción** (OpenRouter con guardrails). FreeLLMAPI queda restringido a desarrollo con datos sintéticos.
- **Verificación independiente**: nada se reporta como confirmado sin evidencia reproducible.
- **Divulgación responsable**: ver [SECURITY.md](https://github.com/flechablanca19/BruceITSupportIA/blob/main/SECURITY.md).

---

## Estructura del repositorio

```text
BruceITSupportIA/
├── .github/                # workflows CI, plantillas de issues y PRs
├── docs/                   # documentación completa y diagramas SVG
├── infra/terraform/        # provider OpenRouter como IaC
├── scripts/                # setup, verificación y scripts auxiliares
├── .editorconfig
├── .env.example            # variables de entorno (nunca commitear valores reales)
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
├── LICENSE                 # contenido propio: Licencia MIT
├── README.md               # esta página — carta de presentación
├── SECURITY.md             # política de seguridad y reporte responsable
├── THIRD_PARTY_LICENSES.md # licencias de los 8 proyectos de terceros
├── opencode.json           # configuración MCP local
└── PRECIOS.local.md        # precios completos (local, ignorado por git)
```

> `repos/`, `.opencode/agents/` y `.opencode/skills/` no se versionan: se reconstruyen localmente con `./scripts/setup.sh`.

---

## Reproducir el entorno

Requisitos: `git`, `curl`, `python3`, `uv` (se instala si falta), **Docker** (para Strix y FreeLLMAPI) y **Node/npm** (solo para FreeLLMAPI).

```bash
git clone https://github.com/flechablanca19/BruceITSupportIA.git
cd BruceITSupportIA

cp .env.example .env          # completar claves: OpenRouter, Strix, threat intel (opcional)
./scripts/setup.sh            # clona repos, instala CLIs, agentes, skill, Terraform y FreeLLMAPI
./scripts/verify-install.sh   # healthcheck completo del stack
```

Opciones de `setup.sh`: `--skip-freellmapi` (no levantar el gateway de desarrollo) y `--upgrade` (reinstalar CLIs).

### Vista previa local de esta web (sin Terraform)

Desde la raíz del repositorio, sin credenciales de nube ni Terraform:

```bash
./scripts/servir-web.sh                    # Python en http://127.0.0.1:8080/
./scripts/servir-web.sh --motor docker     # Nginx con Docker directo
python3 scripts/check-web.py --smoke       # validación + prueba de humo HTTP
./scripts/instalar-web.sh --solo-local     # asistente, opción de vista previa local
```

`servir-web.sh` elige el siguiente puerto libre si 8080 está ocupado, desactiva la caché y usa `index.html` como fallback. Terraform es solo para publicar en la nube o administrar Docker como infraestructura.

---

## Licencia

El contenido propio de este repositorio (documentación, diagramas, configuración, scripts y plantillas) se publica bajo [Licencia MIT](https://github.com/flechablanca19/BruceITSupportIA/blob/main/LICENSE). Las herramientas y repositorios de terceros conservan sus propias licencias; ver [THIRD_PARTY_LICENSES.md](https://github.com/flechablanca19/BruceITSupportIA/blob/main/THIRD_PARTY_LICENSES.md).
