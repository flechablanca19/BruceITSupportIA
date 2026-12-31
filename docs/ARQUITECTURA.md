# Arquitectura — Startup 100% agentes IA (Bruce IT Support IA)

## Tesis

**Agencia de ciberseguridad y soporte IT aumentada por agentes IA para empresas y estudios profesionales hispanohablantes**, con entregables verificados y trazabilidad humana donde el riesgo lo exige. Cada función de la empresa (ingeniería, seguridad, producto, ventas, marketing, finanzas, PM) se ejecuta con agentes orquestados por OpenCode y supervisada por un humano responsable.

## Diagrama lógico

```mermaid
flowchart TB
  subgraph Cliente[Cliente]
    APP[Apps / Código / Infra]
    TICKETS[Soporte IT / Consultas]
    DOCS[Documentos / PDFs / Office]
  end

  subgraph Orquestacion[OpenCode · Orquestador de agentes]
    AGENCY[agency-agents<br/>117 subagentes por rol]
    AUDIT_SKILL[security-audit-skill<br/>auditoría 6 fases con verificación]
    EVAL[SkillEvaluator<br/>calidad/seguridad/impacto de skills]
  end

  subgraph Herramientas[Herramientas especializadas]
    STRIX[strix<br/>pentesting autónomo en Docker]
    CVE[cve-mcp-server<br/>28 tools · NVD · EPSS · KEV · Shodan · VT]
    MD[markitdown<br/>documentos → Markdown]
  end

  subgraph LLM[Capa LLM]
    OR[OpenRouter · producción<br/>keys + guardrails + budgets vía Terraform]
    FAPI[FreeLLMAPI · solo dev<br/>:3011 · failover de tiers gratuitos]
  end

  APP --> STRIX
  APP --> AUDIT_SKILL
  TICKETS --> AGENCY
  DOCS --> MD --> AGENCY
  AGENCY --> AUDIT_SKILL
  AGENCY --> CVE
  AGENCY --> EVAL
  STRIX --> OR
  AUDIT_SKILL --> OR
  AGENCY --> OR
  AGENCY -.dev.-> FAPI
  CVE --> AGENCY
  EVAL --> AGENCY
```

## Capas

### 1. Orquestación (OpenCode)
- Agentes primarios: Build/Plan + agentes de negocio instalados.
- 117 subagentes de `agency-agents` en `.opencode/agents/` (engineering, security, product, design, PM, finance, sales, research). El límite operativo de OpenCode es ~119; las demás divisiones se instalan por demanda.
- Permisos por agente (V2): denegar edición/ejecución en agentes de análisis; `ask` para comandos sensibles.

### 2. Conocimiento y documentos
- `markitdown`: convierte PDFs, Office, HTML, imágenes/audio a Markdown para RAG, propuestas, runbooks y análisis de contratos.
- Cachear Markdown en un store versionado (SQLite/archivos) para no reprocesar.

### 3. Seguridad como producto
- `security-audit-skill`: auditoría source-first en 6 fases (recon → caza guiada por cobertura → validación adversarial → finding schema → verificación independiente → reporte). Solo se ejecuta en modo auditoría completa si el cliente lo pide por escrito.
- `cve-mcp-server`: 28 herramientas de inteligencia (CVE, CVSS, EPSS, KEV, ATT&CK, GitHub advisories, Shodan, VirusTotal, GreyNoise…). Registrado como MCP en `opencode.json`. Funciona sin API keys con fuentes gratuitas; con keys sube rate limits y cobertura.
- `strix`: pentesting dinámico autónomo sobre apps/APIs en sandbox Docker. **Solo sobre targets con autorización escrita**; por defecto contra entornos de staging propios del cliente.
- `SkillEvaluator`: QA de los skills/agentes antes de usarlos con clientes (quality gate + seguridad + impacto real), y a la vez servicio vendible a empresas que construyen agentes.

### 4. Capa LLM y gobierno de costes
- **Producción: OpenRouter** con API key y guardrails. `terraform-provider-openrouter` gestiona workspaces, keys por cliente/agente, BYOK, guardrails y destinos de observabilidad como código (`infra/terraform/`).
- **Desarrollo: FreeLLMAPI** (Docker, puerto 3011) con ruteo y failover de proveedores gratuitos. Su README lo limita a experimentación personal: no usarlo para datos de clientes ni producción.
- Presupuesto mensual objetivo por proyecto: USD 200–500 de inferencia; alertas con budget policies.

### 5. Datos, secretos y aislamiento
- Secretos en `.env` local (0600) o gestor de secretos; nunca en Git. `.env.example` documenta todas las variables.
- Un workspace/guardrail de OpenRouter por cliente en producción; logs de auditoría (cve-mcp escribe `~/.cve-mcp/audit.log`).
- Docker para strix y freellmapi.
- Backups de SQLite de FreeLLMAPI solo si se guardan datos de prueba.

### 6. Observabilidad y QA
- `scripts/verify-install.sh` como smoke test de la plataforma.
- `skillevaluator quality-check` en CI antes de aceptar cambios a skills (`.opencode/skills/` y `repos/agency-agents`).
- Métricas por entrega: tiempo de auditoría, falsos positivos, % findings verificados, coste LLM por proyecto, margen bruto.

## Flujo de entrega de una auditoría (ejemplo)

1. **Intake**: propuesta con alcance, NDA y carta de autorización firmada.
2. **Recon**: `markitdown` digiere documentación del cliente; agentes de `agency-agents` (security/engineering) mapean arquitectura.
3. **Audit**: `security-audit-skill` corre las 6 fases; `cve-mcp-server` enriquece hallazgos con EPSS/KEV/CVSS; `strix` prueba dinámicamente en sandbox.
4. **Verificación**: verifier independiente; findings con severidad, evidencia y fix mínimo.
5. **Entrega**: informe ejecutivo + técnico + matriz de priorización; revisión humana final.
6. **Seguimiento**: re-auditoría de fixes; suscripción mensual de monitorización.

## Roadmap técnico (90 días)

| Fase | Entregable |
|---|---|
| Días 1–14 | Completar `.env`, primer informe demo sobre un repo propio usando security-audit + cve-mcp + strix |
| Días 15–30 | Runbook operativo, plantillas de propuesta/contrato/autorización, Terraform aplicado (workspace + key + guardrail de OpenRouter) |
| Días 31–60 | 3 pilotos (precio reducido), medir coste/tiempo, ajustar permisos y presupuesto LLM |
| Días 61–90 | Productizar oferta (dashboard/entregables), automatizar intake y monitorización; pipeline de ventas con agentes de marketing/sales |

## Riesgos técnicos

| Riesgo | Mitigación |
|---|---|
| Dependencia de tiers gratuitos (freellmapi) | Producir con OpenRouter y budgets; freellmapi solo dev |
| Forks desactualizados vs upstream | Revisar/sincronizar upstream mensualmente |
| `mcp<2` rompe al recrear venv | Script de instalación con pin `mcp<2` (documentado); evaluar portar a mcp 2 |
| Límite ~119 agentes de OpenCode | Mantener 117 del perfil núcleo; instalar divisiones por demanda |
| Hallazgos falsos o acciones destructivas de pentest | Postura source-first, verificación adversarial, sandbox, autorización escrita y HITL |
| Coste de inferencia | Guardrails + budgets por proyecto; medir margen por entrega |
