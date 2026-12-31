# Plan de negocio — Bruce IT Support IA (startup 100% agentes IA)

Decisiones recomendadas (siguiendo "utiliza lo que recomendarías como mejor"):

## 1. Posicionamiento

- **Nombre de trabajo**: Bruce IT Support IA.
- **Qué es**: agencia de **ciberseguridad y soporte IT automatizada con agentes IA** para empresas y estudios profesionales hispanohablantes (Argentina/LATAM y España).
- **Promesa**: "Auditorías de seguridad y soporte IT de nivel enterprise, con tiempo de respuesta de horas y presupuesto a medida, respaldados por evidencia verificada y un responsable humano."
- **Diferenciador**: cada hallazgo se verifica de forma independiente (security-audit-skill + SkillEvaluator) y se enriquece con inteligencia CVE real (EPSS, KEV); los agentes son empleados de la operación, no solo la herramienta.

## 2. Líneas de servicio (precios a solicitud)

> **Precios a solicitud:** los importes vigentes no se publican en el repositorio; se comparten por issue en GitHub. [Solicitá la lista de precios →](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose)

| Servicio | Descripción | Modelo |
|---|---|---|
| **Auditoría Express** | 1 app/API, revisión estática + CVE + fix priorizado | One-off, 1–2 semanas |
| **Auditoría Completa** | Código + infra + pentest dinámico en staging | One-off, 3–4 semanas |
| **Suscripción Ciber-Soporte** (core recurrente) | Monitorización de CVEs relevantes, soporte IT N1/N2, parches, informe mensual | Mensual (Starter / Growth / Enterprise) |
| **Evaluación de Agentes IA** | QA y seguridad de skills/agentes para empresas que automatizan (SkillEvaluator) | One-off |
| **Capacitación / taller IA segura** | Taller para dirección y equipos | One-off |

Reglas comerciales:
- Margen bruto objetivo **≥ 70%** por entrega (coste LLM + infra + revisión humana ≤ 30%).
- No cobrar por hora; cobrar por resultado y suscripción.
- Descuentos y condiciones de piloto se comparten en la propuesta a solicitud.

## 3. Costes y unit economics

| Concepto | Estimado mensual (startup en rampa) |
|---|---|
| Inferencia OpenRouter (3–5 clientes activos) | USD 200–500 |
| Infra (VPS + almacenamiento + backups) | USD 50–120 |
| Herramientas gratuitas/open source | USD 0 |
| Legal/contable/seguros | USD 150–300 |
| Total | ~USD 400–920 |

Con 4 clientes Starter + 1 Growth y costes directos ≤ USD 350, el margen de contribución supera 85% antes de tiempo humano de supervisión.

## 4. Operación 100% agentes (quién hace qué)

| Función | Agentes (agency-agents) | Herramienta de soporte |
|---|---|---|
| Ingeniería / delivery | Engineering (67), Testing (por demanda) | OpenCode + markitdown |
| Seguridad | Security (12) | security-audit-skill, strix, cve-mcp-server |
| Producto | Product (6), Design (10) | OpenCode |
| PM | Project-management (7) | OpenCode |
| Ventas y marketing | Sales (9), Marketing (instalar por demanda) | markitdown (propuestas desde RFP/docs) |
| Finanzas | Finance (5) | Terraform (control de budgets/keys) |
| Investigación | Research (1) | cve-mcp-server |
| QA de agentes | SkillEvaluator | CLI quality-check/validate |

**Gobernanza**: el fundador actúa como único humano accountable (HITL) en: firma de contratos, autorizaciones de pentest, entrega de informes, altas/bajas de clientes y aprobación de gastos > USD 100.

## 5. Go-to-market (90 días)

| Semana | Objetivo |
|---|---|
| 1–2 | Completar `.env`; auditoría demo a un proyecto propio; armar 3 plantillas (propuesta, SOW, autorización) y landing |
| 3–4 | Red de contactos: 50 empresas y estudios locales; ofrecer "Auditoría Express" con 2 cupos piloto con condiciones preferenciales |
| 5–8 | Ejecutar pilotos con agentes; documentar casos; pedir referidos y 2 testimonios |
| 9–10 | Productizar suscripción Ciber-Soporte; automatizar onboarding con agentes; publicar 4 contenidos técnicos |
| 11–13 | Cerrar 3 suscripciones Starter; activar outbound con agentes Sales; revisar KPIs y precios |

**Canales**: LinkedIn + outbound con agentes sales, partnerships con contadores/consultores/MSPs locales, contenido (casos reales), referidos.

**KPIs**: leads calificados/semana, costo de adquisición, tasa de cierre, MRR, churn, margen por entrega, tiempo de entrega, % findings confirmados por el cliente.

## 6. Legal y ética (no negociable)

- **Autorización escrita** por objetivo antes de cualquier prueba con `strix` o acciones activas; alcance y ventana horaria definidos.
- NDA + contrato de servicio; cláusula de confidencialidad y protección de datos.
- `freellmapi` solo para pruebas internas; datos de clientes únicamente por OpenRouter con guardrails/no-logs según plan.
- Reporte responsable de vulnerabilidades (no divulgar antes de plazo acordado).
- Seguro de responsabilidad civil profesional/recolección cibernética antes de clientes enterprise.
- Licencias del stack: MIT/Apache-2.0 compatibles con uso comercial; revisar avisos de terceros.

## 7. Riesgos de negocio

| Riesgo | Mitigación |
|---|---|
| Desconfianza en "100% agentes" | Marca transparente: "agentes IA + supervisión humana"; reportes verificados |
| Coste LLM variable | Presupuesto fijo por proyecto, guardrails y budgets de OpenRouter vía Terraform |
| Responsabilidad por pentest | Contratos, alcance estricto, seguros, pruebas primero en staging |
| Dependencia de forks | Sincronizar upstream; pin de versiones documentado |
| Competencia | Foco nicho hispanohablante + presupuesto a medida + velocidad de entrega |
