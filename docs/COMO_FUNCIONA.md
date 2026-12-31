# Cómo funciona la startup — Manual completo

> Bruce IT Support IA · agencia de **ciberseguridad y soporte IT aumentada por agentes IA** para empresas y estudios profesionales hispanohablantes.
> Documentos relacionados: [Arquitectura](ARQUITECTURA.md) · [Operaciones y SOPs](OPERACIONES.md) · [Modelo de negocio](NEGOCIO.md) · [Instalación](INSTALACION.md).

## Resumen en 1 minuto

1. **Qué es**: una empresa donde cada rol (ingeniería, seguridad, producto, ventas, finanzas, PM) lo ejecutan agentes IA orquestados con OpenCode, supervisados por un fundador humano en las decisiones críticas (HITL).
2. **Qué vende**: auditorías de seguridad verificadas, monitorización continua de vulnerabilidades y soporte IT mensual para empresas y estudios profesionales. Presupuesto a medida, velocidad y rigor de nivel enterprise; los precios se solicitan mediante issue en GitHub.
3. **Cómo gana**: suscripciones mensuales (Starter / Growth / Enterprise) + servicios one-off (Auditoría Express, Auditoría Completa, evaluación de agentes IA, taller IA segura).
4. **Por qué funciona**: el stack instalado convierte trabajo de consultoría caro en pipelines reproducibles; la verificación independiente y el HITL mantienen la confianza y reducen riesgo legal.
5. **Dónde está hoy**: stack instalado y verificado (19 checks OK), documentación y plan listos; faltan claves reales y ejecutar la demo/pilotos.

![Arquitectura de Bruce IT Support IA](assets/arquitectura.svg)

## 1. Qué vende la startup

| Servicio | Problema del cliente | Qué hacen los agentes | Control humano (HITL) | Entregable | Plazo |
|---|---|---|---|---|---|
| **Auditoría Express** | "No sé si mi app es segura" | `markitdown` + `cve-mcp-server` + `security-audit-skill` (revisión acotada) | Fundador valida alcance y hallazgos | Informe con top riesgos y fixes priorizados | 1–2 semanas |
| **Auditoría Completa** | Apps que manejan datos sensibles o clientes enterprise | Las 6 fases de `security-audit-skill` + `strix` en staging + enriquecimiento CVE | Autorización escrita, verificación final | Informe ejecutivo + técnico + matriz de priorización + re-test | 3–4 semanas |
| **Ciber-Soporte** (recurrente) | Falta de equipo IT/seguridad interno | Monitorización CVE, triage con EPSS/KEV, soporte N1/N2, parches, informes | Aprobación de cambios críticos y gastos | SLA mensual + informe + runbook | Mensual |
| **Evaluación de Agentes IA** | Empresas que automatizan sin control de calidad | `SkillEvaluator` (calidad, seguridad, solapamiento, impacto) | Revisión del informe | Score + hallazgos + plan de mejora | 1–2 semanas |
| **Taller IA segura** | Dirección sin alfabetización en IA/seguridad | Agentes preparan material y demo | Fundador dicta | Sesión + material | 1 día |

> **Precios a solicitud:** los importes vigentes se comparten por issue en GitHub. [Solicitá la lista de precios →](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose)

**Regla de oro**: todo lo que implique acceso activo a sistemas del cliente (pentest, escaneo) requiere **carta de autorización firmada** antes de ejecutar. Ver plantilla en [OPERACIONES.md](OPERACIONES.md#sop-03--autorización-de-pentest-y-legal).

## 2. Cómo se organiza la empresa

![Organigrama de agentes](assets/organigrama-agentes.svg)

### Capa humana
- **Fundador accountable (HITL)**: único punto de responsabilidad. Decide contratos, autorizaciones, entrega final, gastos > USD 100 y relaciones con clientes.
- **Especialistas humanos bajo demanda**: pentester senior con certificación (para validar hallazgos críticos y firmar), contador/legal externo, y designer/comercial cuando el volumen lo justifique.

### Capa de agentes (117 activos)
| Departamento | Agentes | Misión en la startup | Herramientas clave |
|---|---:|---|---|
| Engineering | 67 | Construir producto interno, integraciones y ejecutar delivery | OpenCode, markitdown |
| Security | 12 | Auditar, validar vulnerabilidades, redactar hallazgos | security-audit-skill, strix, cve-mcp-server |
| Product | 6 | Convertir necesidades de clientes en servicios y specs | markitdown, OpenCode |
| Design | 10 | Entregables visuales, UX de informes y marca | OpenCode |
| Project Management | 7 | Planificar entregas, riesgos, seguimiento | OpenCode |
| Finance | 5 | Pricing, forecast, control de costes LLM | Terraform, OpenRouter budgets |
| Sales | 9 | Prospección, propuestas, seguimiento | markitdown, agency-agents |
| Research | 1 | Inteligencia CVE y de mercado | cve-mcp-server |

**Agentes on-demand** (en `repos/agency-agents`, no instalados por el límite ≈119 de OpenCode): Marketing 37, Testing 9, Support 6, Paid-media 7, Specialized 59, etc. Se instalan por división cuando una línea de servicio lo requiere (`--division`).

### Matriz de responsabilidades (RACI simplificada)

| Actividad | Agente(s) | Fundador |
|---|---|---|
| Prospección y primer contacto | **R** (Sales) | **A** (aprueba) |
| Mini-scan / propuesta técnica | **R** (Research + markitdown) | **C/I** |
| Contrato, NDA y autorización | **C** | **R/A** (firma) |
| Ejecución de auditoría | **R** (Security + tools) | **C** (supervisa) |
| Verificación de hallazgos | **R** (verifier independiente + SkillEvaluator) | **A** (aprueba entrega) |
| Informe y presentación final | **R** (Design/PM) | **A** (revisa y envía) |
| Soporte IT N1/N2 | **R** (Support/Security) | **I** (escalado) |
| Gastos > USD 100 / cambios críticos | **C** | **A** |
| Seguridad legal y cumplimiento | **C** | **A** (responsable legal) |

## 3. Flujo del cliente de punta a punta

![Flujo del cliente](assets/flujo-cliente.svg)

### Etapa 1 · Lead y diagnóstico (día 0)
- **Entrada**: formulario web, LinkedIn, referido o partner (contador/consultor/MSP).
- **Agentes**: Sales califica (tamaño, sector, urgencia, presupuesto); el lead se puntúa automáticamente.
- **Humano**: llamada de 30 min para entender el dolor y confirmar encaje.
- **Salida**: lead calificado con notas y siguiente paso.

### Etapa 2 · Mini-scan y propuesta express (días 1–3)
- **Entrada**: repositorio/acceso de solo lectura o documentación (PDF/Office/HTML).
- **Agentes**: `markitdown` convierte documentación; Research consulta `cve-mcp-server` (CVEs del stack declarado, EPSS, KEV); se genera diagnóstico preliminar y propuesta con alcance, precio y plazos.
- **Salida**: propuesta express (PDF/MD) enviada por el fundador.
- **Regla**: el mini-scan es pasivo (sin escaneo activo) salvo autorización explícita.

### Etapa 3 · Propuesta, NDA y autorización (días 3–5)
- **Documentos**: SOW (alcance, hitos, precio, exclusiones), NDA, carta de autorización de pentest (objetivos, ventanas horarias, contactos de emergencia, límites).
- **Humano**: fundador firma y valida. **Sin firma no se ejecuta nada activo.**

### Etapa 4 · Ejecución con agentes (semanas 1–3)
- **Seguridad**: `security-audit-skill` ejecuta su workflow de 6 fases; `strix` prueba en staging dentro de Docker; `cve-mcp-server` enriquece cada hallazgo con CVSS/EPSS/KEV/ATT&CK.
- **Documentación**: `markitdown` alimenta el contexto del cliente.
- **PM**: agentes de Project Management mantienen el plan, riesgos y estado por cliente.
- **Salida**: `findings.json` validado contra schema + evidencia + borrador de informe.

### Etapa 5 · Verificación y QA (días antes de la entrega)
- **Verificador independiente**: agente fresco que intenta refutar cada candidato (el skill ya exige esto en su fase 5).
- **SkillEvaluator**: `quality-check` del skill usado y control de regresiones.
- **Humano**: revisión final del informe; valida severidad, redacción y recomendaciones.

### Etapa 6 · Entrega y suscripción
- **Entrega**: informe ejecutivo + informe técnico + plan de fixes priorizado + sesión de cierre (30–45 min).
- **Upsell natural**: Ciber-Soporte mensual para monitorización continua, re-test de fixes y soporte N1/N2.
- **Retención**: informe mensual, revisión trimestral de resultados (QBR ligero).

## 4. Anatomía técnica de una auditoría (6 fases)

| Fase | Objetivo | Quién/Qué la ejecuta | Salida | Control |
|---|---|---|---|---|
| 1. Reconocimiento | Mapear arquitectura, límites de confianza, superficies de entrada | `security-audit-skill` + agentes Security/Engineering + `markitdown` | `architecture.md`, `coverage-ledger.json` | Validación del ledger con `validate-coverage-ledger.cjs` |
| 2. Caza guiada por cobertura | Revisar cada unidad del ledger con hunters aislados | Agentes Security (hunters) + `cve-mcp-server` | Candidatos + checks registrados | Critics de cobertura buscan huecos |
| 3. Validación de candidatos | Intentar refutar cada candidato | Verificador fresco (agente distinto) | Candidatos válidos/rechazados | Regla: sin evidencia fuente no es confirmado |
| 4. Salida estructurada | Normalizar hallazgos | `security-audit-skill` | `findings.json` (confirmed / needs_validation / rejected) | `validate-findings.cjs` contra `report-schema.json` |
| 5. Verificación independiente | Re-chequear claims de fuente y material reemplazado | Verificadores frescos | Registros finales verificados | Re-validación tras cada reemplazo |
| 6. Reporte neutral | Derivar informes del registro verificado | Agentes Design/PM + plantillas | `REPORT.md`, `FINDINGS-DETAIL.md`, `NEEDS-VALIDATION.md` | HITL final del fundador |

**Pentesting dinámico (strix)**: se ejecuta en paralelo sobre un entorno de staging autorizado, con presupuesto de pasos/tiempo y sandbox Docker. Nunca sobre producción sin ventana aprobada y supervisión.

**Enriquecimiento CVE**: `cve-mcp-server` expone 28 herramientas (lookup, búsqueda, EPSS, KEV, CVSS, KEV, ATT&CK, Shodan, VirusTotal, GreyNoise, etc.). Funciona sin API keys con límites gratuitos; con keys mejora límites y cobertura.

## 5. Cómo funciona el Ciber-Soporte mensual

```text
Monitorización CVE (cron/agentes)
   → filtro por stack del cliente (Research + cve-mcp-server)
   → priorización por EPSS/KEV/activo expuesto
   → alerta al cliente (Growth/Enterprise) o resumen semanal (Starter)
   → si requiere acción: ticket N1 (agente) o N2 (agente + fundador)
   → parche/mitigación propuesta → aprobación del cliente → verificación
   → informe mensual con métricas (MTTR, CVEs nuevas, parches, disponibilidad)
```

- **N1 (Starter/Growth)**: dudas, configuración, hardening básico, guía de parcheo. SLA orientativo < 15 min hábiles.
- **N2 (Growth/Enterprise)**: incidentes que requieren cambios en sistemas o análisis profundo. SLA < 4 h.
- **N3 / escalado**: incidente grave o brecha → activar protocolo de incidentes, involucrar pentester senior y abogado; el fundador lidera comunicación.
- **Herramientas**: OpenCode + agentes Support/Security + `cve-mcp-server`; documentación con `markitdown`; runbooks por cliente en `docs` del cliente o workspace separado.

## 6. Rol de cada pieza del stack

| Pieza | Versión instalada | Se usa para | Límites / cuándo NO usarla |
|---|---|---|---|
| **OpenCode** | runtime local | Orquestar agentes, skills y MCP | El runtime de la startup; permisos por agente definidos en config |
| **agency-agents** | 117 agentes | Ejecutar roles de empresa | No cargar >119 en OpenCode; instalar divisiones por demanda |
| **security-audit-skill** | — | Auditoría source-first de 6 fases | Modo completo solo con pedido explícito y alcance |
| **strix** | 1.8.1 | Pentesting autónomo en sandbox Docker | Solo con autorización escrita; revisar coste de tokens |
| **cve-mcp-server** | 0.2.0 (28 tools) | Inteligencia CVE/EPSS/KEV/etc. vía MCP | Sin keys: rate limits gratuitos; no sustituye análisis de código |
| **markitdown** | 0.1.9 | Convertir documentos del cliente a Markdown | Sanitizar entradas no confiables (I/O con privilegios del proceso) |
| **SkillEvaluator** | 1.5.0 | QA de skills/agentes (calidad, seguridad, impacto) | Tier 3 requiere Docker y proveedor LLM; empezar por quality-check |
| **terraform-provider-openrouter** | 0.3.392 | Gestionar keys, guardrails, workspaces, budgets como código | Requiere management key (`sk-or-mgmt-...`) para aplicar |
| **FreeLLMAPI** | v0.16.15 | Gateway LLM gratuito para desarrollo | **Solo dev/experimentación personal**; nunca datos de clientes ni producción |
| **OpenRouter** | SaaS | Inferencia de producción multi-modelo | Configurar guardrails y budgets por proyecto |

## 7. Economía y modelo de negocio

![Proyección de clientes recurrentes](assets/ingresos.svg)

### Estructura de planes (precios a solicitud)
- **Starter**: monitorización CVE del stack, resumen semanal, soporte N1, informe mensual, hasta 2 activos.
- **Growth**: todo lo anterior + auditoría trimestral Express incluida, soporte N2, alertas en < 15 min, hasta 5 activos, 1 sesión mensual.
- **Enterprise**: SLA dedicado, auditoría completa anual, pentesting de staging trimestral, hasta 15 activos, contacto directo con fundador, revisión de cumplimiento.
- **One-off**: Auditoría Express, Auditoría Completa, Evaluación de Agentes IA y Taller IA segura.
- **Precios y descuentos**: se comparten a solicitud mediante issue en GitHub; las condiciones de anualidad y pilotos se informan en la propuesta.

### Costes directos estimados
| Concepto | Mensual (3–5 clientes) |
|---|---:|
| Inferencia OpenRouter | USD 200–500 |
| Infra (VPS, backups, almacenamiento) | USD 50–120 |
| Legal/contable/seguros | USD 150–300 |
| Herramientas open source | USD 0 |
| **Total** | **USD 400–920** |

- Margen bruto objetivo **≥ 70%** (objetivo realista > 85% con 4–6 clientes recurrentes).
- Coste de la hora humana de supervisión (fundador) no se factura al cliente, pero se mide: **≤ 20% del tiempo de entrega**.
- Capacidad operativa recomendada: 1 fundador + agentes sostiene hasta **8–12 suscripciones** antes de necesitar un especialista humano.

### Escenarios de clientes recurrentes a 12 meses (sin one-off)
| Escenario | Clientes M6 | Clientes M12 |
|---|---:|---:|
| Conservador (gráfico) | 4 | 10 |
| Base | 5 | 14 |
| Acelerado | 7 | 20 |

> Los importes de MRR y precios asociados a estos escenarios no se publican en el repositorio; se comparten a solicitud mediante issue en GitHub.

### Camino a rentabilidad
- Punto de equilibrio mensual estimado: **1 suscripción Growth + 1 Starter** cubren costes directos e infra.
- Reinversión sugerida: 40% a adquisición y contenido, 30% a reserva legal/seguros, 30% a producto interno.

## 8. Cadencia operativa

| Ritmo | Ritual | Duración | Responsable |
|---|---|---|---|
| Diario | Triage de tickets y alertas CVE del portafolio | 30 min | Agentes Support/Research + fundador revisa |
| Semanal | Pipeline de ventas, revisión de entregas activas, salud del stack (`verify-install.sh`) | 60 min | Fundador + agentes PM/Sales |
| Mensual | Informes a clientes, conciliación de costes LLM, facturación, revisión de KPIs | 2–3 h | Fundador + Finance |
| Trimestral | Auditoría interna del stack (SkillEvaluator), QBR con clientes Growth/Enterprise, revisión de precios | 1 día | Fundador + Security |

## 9. KPIs y gobierno

- **Comerciales**: leads calificados/semana, tasa de cierre, CAC, pipeline, MRR, churn, NRR.
- **Entrega**: tiempo de ciclo de auditoría (≤ 10 días Express, ≤ 20 días Completa), % de findings confirmados por el cliente, tasa de falsos positivos (< 10%), re-tests aprobados.
- **Operación**: cumplimiento de SLA N1/N2, coste LLM por entrega, margen bruto por proyecto, disponibilidad del stack, incidentes.
- **Calidad de agentes**: score de `skillevaluator quality-check` (≥ 70), regresiones detectadas, cambios aprobados.
- **Revisión**: dashboard mensual simple (Markdown/HTML) generado por agentes Finance/PM.

### Política de HITL (cuándo decide un humano)
- Firma de contrato, NDA y carta de autorización.
- Cualquier acción activa sobre sistemas de clientes (pentest, explotación controlada, cambios en producción).
- Entrega de informes con hallazgos críticos.
- Gasto > USD 100, alta/baja de cliente o de proveedor.
- Incidentes de seguridad o brechas (comunicación y decisión).

## 10. Legal, seguridad y ética

- **Autorización escrita** por objetivo y ventana horaria antes de cualquier prueba activa.
- **NDA + SOW + política de datos**: minimizar datos, no almacenar secretos del cliente, retención definida (ej. 90 días) y borrado seguro.
- **Datos de clientes solo por OpenRouter producción** (guardrails/no-logs según plan). `freellmapi` solo con datos sintéticos.
- **Confidencialidad del stack**: forks y configs no contienen credenciales; `.env` fuera de git.
- **Responsabilidad**: seguro de RC profesional / ciber antes de clientes Enterprise; revisar con abogado las limitaciones de responsabilidad en el SOW.
- **Divulgación responsable**: no publicar vulnerabilidades sin acuerdo y plazo.

## 11. Escalado

| Fase | Clientes | Holgura operativa | Próximo contrato humano |
|---|---|---|---|
| Lanzamiento | 0–3 pilotos | Fundador al 100%, stack recién validado | — |
| Tracción | 3–8 suscripciones | 1 fundador, agentes + plantillas | Pentester senior freelance para firmar hallazgos críticos |
| Crecimiento | 8–20 suscripciones | Productizar dashboard y monitoreo | Account manager / customer success + legal externo |
| Escala | 20–50 suscripciones | Multi-tenant, guardrails por cliente | Equipo humano pequeño (2–4) + orquestación multi-agente |

**Qué automatizar primero**: intake y seguimiento de leads, generación de propuestas, monitorización CVE, informes mensuales, onboarding del cliente. **Qué nunca automatizar sin humano**: autorizaciones, entrega, comunicación de incidentes y contratos.

## 12. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|---|---|---|
| Error o falso positivo en auditoría | Pérdida de confianza | Verificación independiente obligatoria, re-test, revisión HITL |
| Hallazgo mal redactado o insuficiente | Rechazo del cliente | Plantillas estrictas + SkillEvaluator + revisión de Design/PM |
| Coste LLM descontrolado | Márgenes negativos | Budgets y guardrails en OpenRouter vía Terraform; presupuesto por entrega |
| Dependencia de proveedor | Interrupción del servicio | Rutear con OpenRouter (multi-modelo); fallback documentado |
| Dependencia de tiers gratuitos | Legal/operativo | Prohibido en producción; solo dev con `freellmapi` |
| Incidente legal / responsabilidad | Alto | Autorización escrita, contratos, seguros |
| Forks desactualizados | Vulnerabilidades o bugs | Revisión mensual de upstream y parches |
| Fuga de secretos | Grave | `.env` 0600 + `.gitignore` + revisión de logs; rotación de keys |

## 13. Preguntas frecuentes

**¿Es 100% sin humanos?** No: es una empresa operada por agentes con un único humano accountable (HITL). El marketing honesto es "agentes IA + supervisión humana".
**¿Qué pasa si un agente se equivoca?** Los hallazgos se validan de forma adversarial y se verifican de forma independiente; nada se entrega sin revisión del fundador.
**¿Puedo usar FreeLLMAPI para clientes?** No. Su licencia/README lo limita a experimentación personal; producción va por OpenRouter.
**¿Puedo correr strix contra cualquier web?** No. Solo objetivos autorizados por escrito (idealmente staging propio o del cliente con contrato).
**¿Cómo se factura?** Suscripción mensual con tarjeta/transferencia + one-off contra hitos; moneda y condiciones se acuerdan en la propuesta. Los precios se solicitan por issue en GitHub.
**¿Qué pasa si un cliente se va?** Offboarding: devolución de accesos, borrado de datos según retención, informe final de cierre.
**¿Dónde veo el detalle operativo?** En [OPERACIONES.md](OPERACIONES.md): SOPs, checklists, plantillas y comandos.
