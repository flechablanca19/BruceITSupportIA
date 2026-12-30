<div align="center">
  <img src="docs/assets/banner.svg" alt="BruceITSupportIA — Ciberseguridad y soporte IT operado por agentes IA" width="100%">
  <br><br>

  [![Licencia MIT](https://img.shields.io/badge/Licencia-MIT-e02878?style=flat-square)](LICENSE)
  [![Documentación](https://img.shields.io/badge/Documentaci%C3%B3n-completa-9d174d?style=flat-square)](docs/README.md)
  [![Agentes IA](https://img.shields.io/badge/Agentes%20IA-117-243b63?style=flat-square)](docs/COMO_FUNCIONA.md)
  [![Stack](https://img.shields.io/badge/Stack-OpenCode%20%C2%B7%20OpenRouter%20%C2%B7%20Terraform-101828?style=flat-square)](docs/ARQUITECTURA.md)
  [![Pilotos](https://img.shields.io/badge/Pilotos-3%20cupos%20abiertos-be185d?style=flat-square)](#programa-piloto)
  [![CI](https://img.shields.io/badge/CI-calidad%20del%20repo-9d174d?style=flat-square)](../../actions)

  <h3>Ciberseguridad y soporte IT de nivel enterprise, con alcance y presupuesto a medida.</h3>

  <p>
    <strong>BruceITSupportIA</strong> es una agencia de ciberseguridad y soporte IT
    <strong>operada por agentes de IA</strong> y supervisada por humanos en las decisiones críticas.
    Encontramos y corregimos riesgos reales en aplicaciones, infraestructura y operación diaria de
    empresas y estudios profesionales hispanohablantes — con evidencia verificada, entregables claros y presupuesto a medida.
  </p>
</div>

> **Estado:** `v0.1.0` · Stack instalado y verificado (19/19 checks) · Buscando 3 clientes piloto.

---

## Por qué BruceITSupportIA

- **Rigor de enterprise**: auditorías *source-first* en 6 fases con validación adversarial y verificación independiente. Cada hallazgo incluye evidencia, severidad y fix mínimo.
- **Inteligencia real de amenazas**: enriquecimiento con CVE, CVSS, EPSS, KEV y catálogos de explotación activa a través de 28 herramientas MCP.
- **Velocidad de agentes**: 117 agentes especializados cubren ingeniería, seguridad, producto, diseño, ventas, PM y finanzas. El trabajo pesado corre en horas, no en semanas.
- **Confianza y control**: un responsable humano firma contratos, autoriza pruebas y aprueba cada entrega. Ninguna prueba activa se ejecuta sin autorización escrita.
- **Presupuesto a medida**: suscripciones mensuales y auditorías one-off con alcance y plazos definidos. Los precios se comparten a solicitud mediante un issue en GitHub.

## Servicios

> **Precios a solicitud:** los importes de auditorías, Ciber-Soporte y talleres se comparten por issue en GitHub. [Solicitá la lista de precios o una propuesta →](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose)

| Servicio | Para quién | Qué incluye | Plazo |
|---|---|---|---|
| **Auditoría Express** | Empresas y estudios que necesitan saber si su app es segura | Revisión estática, CVEs del stack, top riesgos y fixes priorizados | 1–2 semanas |
| **Auditoría Completa** | Apps con datos sensibles o clientes enterprise | 6 fases de auditoría, pentest en staging, verificación independiente y re-test | 3–4 semanas |
| **Ciber-Soporte** *(suscripción)* | Empresas sin equipo IT/seguridad interno | Monitorización CVE, alertas EPSS/KEV, soporte N1/N2, parches e informe mensual | Mensual |
| **Evaluación de Agentes IA** | Empresas que automatizan con agentes | QA de calidad, seguridad, solapamiento e impacto con SkillEvaluator | 1–2 semanas |
| **Taller IA segura** | Dirección y equipos | Alfabetización en IA y seguridad con demo práctica | 1 día |

> ¿No sabés qué necesitás? [Pedí un diagnóstico](#programa-piloto) sin costo y te recomendamos el alcance mínimo suficiente.

## Cómo trabajamos

![Flujo del cliente: de lead a suscripción en 6 etapas](docs/assets/flujo-cliente.svg)

1. **Diagnóstico** — llamada de 30 minutos y mini-scan pasivo de documentación y stack.
2. **Propuesta y autorización** — SOW, NDA y carta de autorización firmados antes de tocar cualquier sistema.
3. **Ejecución con agentes** — auditoría en 6 fases, pentest en staging y enriquecimiento CVE.
4. **Verificación y QA** — validación adversarial, verificador independiente y revisión humana.
5. **Entrega** — informes ejecutivo y técnico, plan de remediación priorizado y sesión de cierre.
6. **Acompañamiento** — Ciber-Soporte mensual con monitorización continua y re-test de fixes.

## Arquitectura

![Arquitectura de BruceITSupportIA](docs/assets/arquitectura.svg)

OpenCode orquesta agentes, skills y servidores MCP; las herramientas especializadas ejecutan el trabajo técnico; **OpenRouter** y Terraform gobiernan la capa LLM (keys por cliente, guardrails y presupuestos). FreeLLMAPI se usa únicamente en desarrollo local, nunca con datos de clientes.

## Equipo de agentes

![Organigrama de agentes de BruceITSupportIA](docs/assets/organigrama-agentes.svg)

**117 agentes activos** en 8 departamentos: Engineering (67), Security (12), Design (10), Sales (9), Project Management (7), Product (6), Finance (5) y Research (1). El fundador actúa como único responsable humano (*Human in the Loop*): firma contratos y autorizaciones, aprueba gastos y valida cada entrega.

## Stack tecnológico

Construimos sobre herramientas open source y servicios con uso comercial permitido (MIT / Apache-2.0). Versiones exactas, comandos y notas de reproducción en [docs/INSTALACION.md](docs/INSTALACION.md).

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

## Seguridad y ética

- **Autorización escrita obligatoria** para cualquier prueba activa (pentest, escaneo, explotación controlada), con alcance, objetivos y ventana horaria definidos.
- **Human in the Loop** en contratos, autorizaciones, cambios críticos, gastos y entregas.
- **Datos de clientes solo en producción** (OpenRouter con guardrails). FreeLLMAPI queda restringido a desarrollo con datos sintéticos.
- **Verificación independiente**: nada se reporta como confirmado sin evidencia reproducible.
- **Divulgación responsable**: ver [SECURITY.md](SECURITY.md).

## Documentación

| Documento | Qué vas a encontrar |
|---|---|
| [Cómo funciona la startup](docs/COMO_FUNCIONA.md) | Manual completo: modelo, organización, flujo del cliente, auditoría, economía, KPIs y FAQ |
| [Operaciones y SOPs](docs/OPERACIONES.md) | Procedimientos, checklists, plantillas legales y SLAs |
| [Arquitectura](docs/ARQUITECTURA.md) | Capas técnicas, flujos y riesgos |
| [Plan de negocio](docs/NEGOCIO.md) | Posicionamiento, líneas de servicio, costes y roadmap de 90 días (precios a solicitud) |
| [Instalación](docs/INSTALACION.md) | Stack, versiones, notas y reinstalación reproducible |
| [Memoria y tokens](docs/MEMORIA_Y_TOKENS.md) | Ampliación: 19 repos adicionales y herramientas de memoria/ahorro de tokens (`agentmemory`, `codebase-memory-mcp`, `cost-xray`, `OmniRoute`) |
| [Índice de documentación](docs/README.md) | Mapa completo de documentos y gráficos |
| [One-pager visual](docs/startup-onepager.html) | Resumen visual para compartir (descargar y abrir en el navegador) |
| [Publicación en GitHub](docs/PUBLICACION_GITHUB.md) | Checklist de presentación del repositorio |

<details>
<summary><strong>Ver roadmap de 90 días y proyección de ingresos</strong></summary>

<br>

![Roadmap de 90 días](docs/assets/roadmap-90-dias.svg)

![Proyección de ingresos recurrentes](docs/assets/ingresos.svg)

</details>

## Estructura del repositorio

```text
BruceITSupportIA/
├── .github/
│   ├── ISSUE_TEMPLATE/          # solicitud de auditoría, bug y mejora
│   ├── workflows/ci.yml         # validación de docs, enlaces y scripts
│   └── pull_request_template.md
├── docs/
│   ├── assets/                  # logos BRUCE, banner, social preview y 5 diagramas SVG
│   ├── COMO_FUNCIONA.md         # manual de la startup
│   ├── OPERACIONES.md           # SOPs, plantillas y SLAs
│   ├── ARQUITECTURA.md
│   ├── NEGOCIO.md
│   ├── INSTALACION.md
│   ├── MEMORIA_Y_TOKENS.md      # ampliación: memoria/contexto y ahorro de tokens
│   ├── PUBLICACION_GITHUB.md
│   ├── README.md                # índice de documentación
│   └── startup-onepager.html
├── infra/terraform/             # provider de OpenRouter como IaC
├── scripts/
│   ├── setup.sh                 # bootstrap del stack completo
│   ├── setup-extra.sh           # 19 repos adicionales + herramientas de memoria/tokens
│   ├── verify-install.sh        # healthcheck del stack base
│   ├── verify-extra.sh          # healthcheck de la ampliación
│   ├── start-freellmapi.sh      # FreeLLMAPI solo desarrollo
│   ├── mcp-cve.sh               # wrapper del MCP local
│   └── check-repo.py            # validación de links, JSON, SVG, YAML y secretos
├── .editorconfig
├── .env.example
├── .gitignore
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── LICENSE
├── README.md
├── SECURITY.md
├── THIRD_PARTY_LICENSES.md
└── opencode.json
```

> `repos/`, `.opencode/agents/` y `.opencode/skills/` no se versionan: se reconstruyen localmente con `./scripts/setup.sh`.

## Reproducir el entorno

Requisitos: `git`, `curl`, `python3`, `uv` (se instala si falta), Docker (para Strix y FreeLLMAPI) y Node/npm (solo para FreeLLMAPI).

```bash
git clone https://github.com/flechablanca19/BruceITSupportIA.git
cd BruceITSupportIA

cp .env.example .env          # completar claves: OpenRouter, Strix, threat intel (opcional)
./scripts/setup.sh            # clona repos, instala CLIs, agentes, skill, Terraform y FreeLLMAPI
./scripts/verify-install.sh   # healthcheck completo del stack
```

Opciones de `setup.sh`: `--skip-freellmapi` (no levantar el gateway de desarrollo) y `--upgrade` (reinstalar CLIs).

## Programa piloto

Estamos abriendo **3 cupos piloto** para empresas y estudios profesionales que quieran una primera **Auditoría Express** con condiciones preferenciales a consultar, a cambio de feedback y un caso de éxito anonimizado. [Solicitá los precios y condiciones del programa piloto →](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose)

- **Solicitar diagnóstico:** [abrí un issue con el formulario guiado](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose). Es público, así que no incluyas información confidencial.
- **Consulta privada o NDA:** escribile a [@flechablanca19](https://github.com/flechablanca19) por GitHub.

## Licencia

El contenido propio de este repositorio (documentación, diagramas, configuración, scripts y plantillas) se publica bajo [Licencia MIT](LICENSE). Las herramientas y repositorios de terceros conservan sus propias licencias; ver [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
