# Licencias de terceros

El contenido propio de este proyecto (documentación, configuración, scripts, diagramas y plantillas) se distribuye bajo la **MIT License** — ver [LICENSE](LICENSE).

Los repositorios clonados en `repos/` y las herramientas instaladas conservan sus propias licencias. Cada uno incluye su archivo `LICENSE` completo dentro de su carpeta.

| Componente | Repositorio origen | Licencia | Copyright |
|---|---|---|---|
| markitdown | `microsoft/markitdown` (fork `flechablanca19/markitdown`) | MIT | © Microsoft Corporation |
| agency-agents | `msitarzewski/agency-agents` | MIT | © 2025 Michael Sitarzewski |
| terraform-provider-openrouter | `OpenRouterTeam/terraform-provider-openrouter` (fork `flechablanca19/...`) | MIT | © 2026 OpenRouter, Inc. |
| strix | `usestrix/strix` (fork `flechablanca19/strix`) | Apache-2.0 | © usestrix / contribuyentes |
| cve-mcp-server | `mukul975/cve-mcp-server` (fork `flechablanca19/cve-mcp-server`) | Apache-2.0 | © mukul975 / contribuyentes |
| security-audit-skill | `cloudflare/security-audit-skill` (fork `flechablanca19/...`) | MIT | © 2025-2026 Cloudflare, Inc. |
| freellmapi | `tashfeenahmed/freellmapi` (fork `flechablanca19/freellmapi`) | MIT | © 2026 Tashfeen Ahmed |
| SkillEvaluator | `NVIDIA/SkillEvaluator` (fork `flechablanca19/SkillEvaluator`) | Apache-2.0 | © 2026 NVIDIA Corporation & affiliates |
| Terraform | HashiCorp | BUSL-1.1 (herramienta CLI, uso permitido) | © HashiCorp, Inc. |
| agentmemory | `rohitg00/agentmemory` | Apache-2.0 | © Rohit Ghumare y contribuyentes |
| codebase-memory-mcp | `DeusData/codebase-memory-mcp` | MIT | © 2025 DeusData |
| cost-xray | `tigerless-labs/cost-xray` | MIT | © 2026 Tigerless Labs |
| OmniRoute | `cheaper-inference/OmniRoute` | MIT | © 2026 Cheaper Inference / Diego Souza |

### Repositorios adicionales clonados para evaluación (no instalados)

En `repos/` también pueden existir 19 clones adicionales incorporados el 2026-12-30 (ver [docs/MEMORIA_Y_TOKENS.md](docs/MEMORIA_Y_TOKENS.md)). No se distribuyen en este repositorio y cada uno conserva su licencia: MIT (AnywhereMCP, NeuroSploit, redcat, spec-kit, sherlock-rs, hexstrike-ai, freefall, awesome-osint-arsenal), Apache-2.0 (DeskDive, Decepticon, vigil), GPL (IP-Link), AGPL-3.0 (ARTEX, codx-cloud-engine) y Ultron (sin archivo LICENSE; su README declara MIT). Antes de usar o redistribuir cualquiera, revisar su archivo de licencia dentro del clon.

## Notas

- **cve-mcp-server**: el badge del README upstream muestra MIT, pero el archivo `LICENSE` del repositorio es **Apache License 2.0**; se toma el archivo `LICENSE` como fuente de verdad.
- **Apache-2.0** requiere conservar avisos de copyright y el archivo de licencia, e indicar cambios si se modifican esos repositorios.
- **MIT** requiere conservar el aviso de copyright y la licencia en copias sustanciales.
- `repos/freellmapi` está limitado por su propio README a **experimentación personal / desarrollo**; no debe usarse para datos de clientes ni como servicio de producción.
- Las herramientas de seguridad (`strix`, `security-audit-skill`, `cve-mcp-server`) deben usarse únicamente sobre objetivos con autorización escrita.
- Las marcas y nombres de terceros pertenecen a sus respectivos titulares; su mención no implica respaldo.

## Uso comercial

Todas las licencias del stack (MIT / Apache-2.0) permiten uso comercial. Antes de distribuir un producto derivado, revisar los archivos `LICENSE` y `NOTICE` de cada repo en `repos/`.
