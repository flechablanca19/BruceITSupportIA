# Changelog

Todos los cambios notables de este proyecto se documentan en este archivo.

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el versionado usa [Semantic Versioning](https://semver.org/lang/es/).

## [No publicado] - 2026-12-30

### Cambiado

- **Enfoque comercial**: se unificó el posicionamiento hacia empresas y estudios profesionales hispanohablantes en documentación, one-pager, diagramas y metadatos de GitHub.
- **Precios a solicitud**: se retiraron los importes públicos de README, documentación, one-pager, plantilla de issue y gráfico de ingresos; en GitHub se indican como "a solicitud" mediante el formulario de issue, mientras que el detalle de precios queda en un archivo local ignorado por git (`PRECIOS.local.md`).

### Agregado

- **Vista previa local sin Terraform**: `scripts/servir-web.sh` sirve `web/` en `127.0.0.1:8080` (puerto libre automático) con motor Python sin dependencias o Docker directo reutilizando `infra/terraform/site/modules/docker/nginx.conf`; `scripts/check-web.py --smoke` ejecuta una prueba de humo HTTP en CI y local; `scripts/instalar-web.sh` incorpora la opción 7 / `--solo-local`; `verify-install.sh` verifica el camino local y la documentación (`README.md`, `web/README.md`, `docs/DESPLIEGUE_MULTINUBE.md`) lo explica.
- **Validador del paquete `web/`**: `scripts/check-web.py` revisa archivos obligatorios, HTML, anclas, recursos locales, JSON-LD, metadatos SEO, marca visible `IT Support IA`, enlaces de `web/docs/*.md` y SVG; el workflow `ci.yml` ahora ejecuta `check-site.py`, `check-web.py` y `py_compile` de los scripts Python.
- **SEO del paquete desplegable**: `web/index.html` incorpora el mismo JSON-LD (`Organization`, `WebSite`, servicios y FAQ) que `docs/index.html`, y ambos one-pagers enlazan al inicio (`index.html`).
- **Despliegue multinube con Terraform**: `infra/terraform/site/` con stacks independientes y módulos reutilizables para **AWS** (S3 privado + CloudFront + ACM/Route 53 opcional), **Azure** (Storage Account + static website + CDN opcional), **Google Cloud** (Cloud Storage + HTTPS Load Balancer/Cloud CDN opcional), **DigitalOcean** (Spaces + CDN opcional), **Huawei Cloud** (OBS + website hosting) y **Docker local** (proveedor `kreuzwerker/docker` + contenedor Nginx local); cada stack incluye su `.env.example` (el `.env` local queda ignorado por git y `deploy-web.sh` lo carga solo); incluye `scripts/deploy-web.sh`, el asistente interactivo `scripts/instalar-web.sh` (preguntas simples por proveedor, genera `.env` + `terraform.tfvars`, valida, planifica/aplica y detecta puertos libres en Docker), validación CI en `.github/workflows/terraform.yml`, despliegue manual por nube en `.github/workflows/deploy-web.yml` (reusable `_terraform-cloud.yml`) y guía en `infra/terraform/site/README.md` + `docs/DESPLIEGUE_MULTINUBE.md`.
- **Nueva identidad visual BRUCE**: logos oficiales de **BRUCE Protección Digital** y **BRUCE Forense Digital** (variantes para fondo claro y oscuro) en `docs/assets/`, isotipo cuadrado `logo.svg`, banner y social preview renovados, y los 5 diagramas SVG más el one-pager recoloreados con la paleta de la marca (magenta `#E02878`, azul marino `#101828`, blanco `#F8F8F8` y negro `#000008`).
- **Protección de marca**: la carpeta fuente `logo BRUCE/` queda ignorada por git (solo se publican los assets derivados en `docs/assets/`) y `scripts/check-repo.py` la excluye de la validación.

- **Ampliación del stack**: 19 repositorios adicionales clonados en `repos/` (ignorados por git) y documentados en `docs/MEMORIA_Y_TOKENS.md`.
- **Herramientas de memoria y ahorro de tokens instaladas**: `agentmemory` (memoria persistente local, MCP con 9 herramientas core y plugin de OpenCode), `codebase-memory-mcp` (grafo de código local vía MCP), `cost-xray` (atribución de tokens/costos para Claude Code) y `OmniRoute` (gateway con compresión de prompts, instalado sin dejar corriendo).
- **Scripts**: `setup-extra.sh` (clona los 19 repos e instala las 4 herramientas de forma idempotente) y `verify-extra.sh` (healthcheck de la ampliación).
- **Documentación**: `docs/MEMORIA_Y_TOKENS.md` con el detalle de cada herramienta, su configuración, criterios de selección y estado de los 19 repos; actualizadas las referencias en `README.md`, `docs/README.md`, `docs/INSTALACION.md` y `THIRD_PARTY_LICENSES.md`.

## [0.1.0] - 2026-12-30

Primera versión pública del repositorio de Bruce IT Support IA.

### Agregado

- **Documentación de la startup**: manual completo de funcionamiento, SOPs operativos, arquitectura técnica, plan de negocio e instalación reproducible.
- **Identidad visual**: logo, banner para README, imagen de vista previa social (`docs/assets/social-preview.png`) y 5 diagramas SVG (arquitectura, flujo del cliente, organigrama de agentes, roadmap de 90 días y proyección de ingresos).
- **One-pager HTML** listo para compartir (`docs/startup-onepager.html`).
- **Scripts**: `setup.sh` (bootstrap del stack), `verify-install.sh` (healthcheck), `start-freellmapi.sh`, `mcp-cve.sh` y `check-repo.py` (validación de enlaces, JSON, SVG, YAML y secretos).
- **Configuración OpenCode** con el MCP local `cve-mcp` (`opencode.json`) y `.env.example` con todas las variables documentadas.
- **Infraestructura como código**: configuración Terraform base para el provider de OpenRouter (`infra/terraform`).
- **Archivos de comunidad**: política de seguridad, guía de contribución, código de conducta, plantillas de issues y Pull Requests, y workflow de CI para validar el repositorio.
- **Licencias**: `LICENSE` (MIT) y `THIRD_PARTY_LICENSES.md` con las licencias de los 8 proyectos de terceros utilizados.
