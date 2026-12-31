<div align="center">
  <img src="docs/assets/banner-bruce.svg" alt="Bruce IT Support IA — Ciberseguridad y soporte IT operado por agentes IA" width="100%">
  <br><br>

  [![Licencia MIT](https://img.shields.io/badge/Licencia-MIT-e02878?style=flat-square)](LICENSE)
  [![Documentación](https://img.shields.io/badge/Documentaci%C3%B3n-completa-9d174d?style=flat-square)](docs/README.md)
  [![Agentes IA](https://img.shields.io/badge/Agentes%20IA-117-243b63?style=flat-square)](docs/COMO_FUNCIONA.md)
  [![Stack](https://img.shields.io/badge/Stack-OpenCode%20%C2%B7%20OpenRouter%20%C2%B7%20Terraform-101828?style=flat-square)](docs/ARQUITECTURA.md)
  [![Web](https://img.shields.io/badge/Web-multinube%20%2B%20Docker%20local-e02878?style=flat-square)](docs/DESPLIEGUE_MULTINUBE.md)
  [![Pilotos](https://img.shields.io/badge/Pilotos-3%20cupos%20abiertos-be185d?style=flat-square)](#programa-piloto)
  [![CI](https://img.shields.io/badge/CI-calidad%20del%20repo-9d174d?style=flat-square)](../../actions)

  <h3>Ciberseguridad y soporte IT de nivel enterprise, con alcance y presupuesto a medida.</h3>

  <p>
    <strong>Bruce IT Support IA</strong> es una agencia de ciberseguridad y soporte IT
    <strong>operada por agentes de IA</strong> y supervisada por humanos en las decisiones críticas.
    Encontramos y corregimos riesgos reales en aplicaciones, infraestructura y operación diaria de
    empresas y estudios profesionales hispanohablantes — con evidencia verificada, entregables claros y presupuesto a medida.
  </p>
</div>

**Precios a solicitud:** [Solicitar propuesta y precios ↗](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose)

---

## 🚀 Estado actual

- **Versión:** `main` — web multinube, vista previa local sin Terraform y validadores en CI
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

<details>
<summary><strong>Ver roadmap de 90 días y proyección de ingresos</strong></summary>

<br>

![Roadmap de 90 días](docs/assets/roadmap-90-dias.svg)

![Proyección de ingresos recurrentes](docs/assets/ingresos.svg)

</details>

---

## Cómo trabajamos

![Flujo del cliente: de lead a suscripción en 6 etapas](docs/assets/flujo-cliente.svg)

1. **Diagnóstico** — llamada de 30 min y mini-scan pasivo de documentación y stack.
2. **Propuesta y autorización** — SOW, NDA y carta de autorización firmados antes de tocar cualquier sistema.
3. **Ejecución con agentes** — auditoría en 6 fases, pentest en staging y enriquecimiento CVE.
4. **Verificación y QA** — validación adversarial, verificador independiente y revisión humana.
5. **Entrega** — informes ejecutivo y técnico, plan de remediación priorizado y sesión de cierre.
6. **Acompañamiento** — Ciber-Soporte mensual con monitorización continua y re-test de fixes.

---

## Arquitectura

![Arquitectura de Bruce IT Support IA](docs/assets/arquitectura.svg)

OpenCode orquesta agentes, skills y servidores MCP; las herramientas especializadas ejecutan el trabajo técnico; **OpenRouter** y Terraform gobiernan la capa LLM (keys por cliente, guardrails y presupuestos). FreeLLMAPI se usa únicamente en desarrollo local, nunca con datos de clientes.

## Equipo de agentes

![Organigrama de agentes de Bruce IT Support IA](docs/assets/organigrama-agentes.svg)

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

---

## Seguridad y ética

- **Autorización escrita obligatoria** para cualquier prueba activa (pentest, escaneo, explotación controlada), con alcance, objetivos y ventana horaria definidos.
- **Human in the Loop** en contratos, autorizaciones, cambios críticos, gastos y entregas.
- **Datos de clientes solo en producción** (OpenRouter con guardrails). FreeLLMAPI queda restringido a desarrollo con datos sintéticos.
- **Verificación independiente**: nada se reporta como confirmado sin evidencia reproducible.
- **Divulgación responsable**: ver [SECURITY.md](SECURITY.md).

---

## Estructura del repositorio

```text
BruceITSupportIA/
├── .github/                # workflows CI, plantillas de issues y PRs
├── docs/                   # documentación completa y diagramas SVG
├── infra/terraform/        # provider OpenRouter como IaC
├── infra/terraform/site/   # despliegue de la web (AWS, Azure, GCP, DigitalOcean, Huawei y Docker local)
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

---

## Despliegue de la web (multinube)

La carpeta `web/` contiene la landing con el autodiagnóstico. Se puede publicar con Terraform en **AWS, Azure, Google Cloud, DigitalOcean o Huawei Cloud**, o en local con **Docker** (contenedor Nginx), mediante stacks independientes por destino. Cada stack tiene su plantilla `.env.example` (copiala a `.env`, ignorado por git) para sus credenciales:

```bash
./scripts/instalar-web.sh              # asistente con preguntas por proveedor (recomendado)
./scripts/deploy-web.sh all validate   # formato + validate de los 6 stacks (sin credenciales)
./scripts/deploy-web.sh aws plan
./scripts/deploy-web.sh aws apply
./scripts/deploy-web.sh docker apply   # local en http://localhost:8080/
```

### Vista previa local sin Terraform

Para probar `web/` sin credenciales ni Terraform:

| Camino | Comando | Requisitos |
| --- | --- | --- |
| Servidor Python (recomendado) | `./scripts/servir-web.sh` | `python3` |
| Docker directo (mismo `nginx.conf` del stack) | `./scripts/servir-web.sh --motor docker` | Docker activo |
| Prueba de humo HTTP | `python3 scripts/check-web.py --smoke` | `python3` |
| Asistente, opción 7 | `./scripts/instalar-web.sh --solo-local` | `python3` o Docker |

`servir-web.sh` escucha en `127.0.0.1:8080` (si está ocupado usa el siguiente puerto libre), desactiva la caché, sirve `index.html` como fallback y bloquea el listado de directorios. Terraform solo es necesario para publicar en la nube o administrar el contenedor Docker como infraestructura; para una vista previa rápida alcanza con Python.

Guía completa de recursos, credenciales, dominios, estado remoto y CI/CD: [infra/terraform/site/README.md](infra/terraform/site/README.md). Resumen: [docs/DESPLIEGUE_MULTINUBE.md](docs/DESPLIEGUE_MULTINUBE.md).

---

## Licencia

El contenido propio de este repositorio (documentación, diagramas, configuración, scripts y plantillas) se publica bajo [Licencia MIT](LICENSE). Las herramientas y repositorios de terceros conservan sus propias licencias; ver [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
