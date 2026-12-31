# Documentación · Bruce IT Support IA

Índice de toda la documentación de la startup. Si es tu primera vez, empezá por el [README principal](../README.md) o por [Cómo funciona la startup](COMO_FUNCIONA.md).

## Recorridos sugeridos

| Si sos… | Leé en este orden |
|---|---|
| **Cliente o socio** | [Cómo funciona](COMO_FUNCIONA.md) → [One-pager visual](startup-onepager.html) → [Plan de negocio](NEGOCIO.md) |
| **Técnico / auditor** | [Arquitectura](ARQUITECTURA.md) → [Instalación](INSTALACION.md) → [Operaciones y SOPs](OPERACIONES.md) |
| **Operador de la startup** | [COMO_FUNCIONA](COMO_FUNCIONA.md) → [OPERACIONES](OPERACIONES.md) → [NEGOCIO](NEGOCIO.md) → [INSTALACION](INSTALACION.md) |

## Documentos

| Documento | Contenido |
|---|---|
| [COMO_FUNCIONA.md](COMO_FUNCIONA.md) | Manual completo: qué vende, organización y RACI, flujo del cliente, anatomía de una auditoría, Ciber-Soporte, economía, KPIs, legal, escalado y FAQ |
| [OPERACIONES.md](OPERACIONES.md) | 10 SOPs paso a paso, checklists, plantillas (propuesta, autorización de pentest, SLA, DoD) y cadencia operativa |
| [ARQUITECTURA.md](ARQUITECTURA.md) | Arquitectura técnica: capas, flujos, gobierno de costes, riesgos y roadmap técnico |
| [NEGOCIO.md](NEGOCIO.md) | Posicionamiento, líneas de servicio, costes, go-to-market y riesgos de negocio (precios a solicitud) |
| [INSTALACION.md](INSTALACION.md) | Qué se instaló, versiones, comandos, notas de reinstalación y uso de `setup.sh` |
| [MEMORIA_Y_TOKENS.md](MEMORIA_Y_TOKENS.md) | Ampliación: 19 repos adicionales, herramientas de memoria y ahorro de tokens instaladas (`agentmemory`, `codebase-memory-mcp`, `cost-xray`, `OmniRoute`) |
| [PUBLICACION_GITHUB.md](PUBLICACION_GITHUB.md) | Checklist de presentación del repositorio (descripción, topics, social preview) |
| [DESPLIEGUE_MULTINUBE.md](DESPLIEGUE_MULTINUBE.md) | Despliegue Terraform de la web en AWS, Azure, GCP, DigitalOcean, Huawei Cloud y local con Docker (guía completa en `infra/terraform/site/README.md`) |
| [startup-onepager.html](startup-onepager.html) | One-pager visual autocontenido para compartir con clientes o inversores |

> **Precios:** no se publican en este repositorio. Se comparten a solicitud mediante un issue en GitHub ([solicitar lista de precios](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose)).

## Gráficos

Todos los gráficos están en `docs/assets/` en SVG (editables como texto) salvo la vista previa social y los logos oficiales de BRUCE, que son PNG.

La identidad visual usa la paleta de los logos de BRUCE: magenta `#E02878`, azul marino `#101828`, blanco `#F8F8F8` y negro `#000008` (con tonos derivados `#9D174D`, `#BE185D`, `#F472B6` y `#F9A8D4`). El material fuente original no se versiona; solo se publican los assets derivados en `docs/assets/`.

| Archivo | Qué muestra |
|---|---|
| `assets/banner-bruce.svg` | Portada del README con la marca BRUCE |
| `assets/logo.svg` | Isotipo cuadrado BRUCE (favicon y avatares) |
| `assets/bruce-proteccion-blanco.png` | Logo oficial BRUCE Protección Digital para fondos oscuros |
| `assets/bruce-proteccion-oscuro.png` | Logo oficial BRUCE Protección Digital para fondos claros |
| `assets/bruce-forense-blanco.png` | Logo oficial BRUCE Forense Digital para fondos oscuros |
| `assets/bruce-forense-oscuro.png` | Logo oficial BRUCE Forense Digital para fondos claros |
| `assets/social-preview.png` | Imagen de vista previa para GitHub (1280×640) |
| `assets/arquitectura.svg` | Capas del stack y flujos entre componentes |
| `assets/flujo-cliente.svg` | Flujo del cliente de punta a punta (6 etapas) |
| `assets/organigrama-agentes.svg` | Departamentos de agentes y rol del fundador (HITL) |
| `assets/roadmap-90-dias.svg` | Plan de ejecución de 4 fases con metas al día 90 |
| `assets/ingresos.svg` | Proyección de clientes recurrentes a 12 meses (escenario conservador) |

## Documentos raíz

- [README principal](../README.md) — carta de presentación
- [Política de seguridad](../SECURITY.md) — divulgación responsable
- [Contribución](../CONTRIBUTING.md) · [Código de conducta](../CODE_OF_CONDUCT.md)
- [Licencia MIT](../LICENSE) · [Licencias de terceros](../THIRD_PARTY_LICENSES.md)
- [Changelog](../CHANGELOG.md)
