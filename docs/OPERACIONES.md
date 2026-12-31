# Operaciones y SOPs — Bruce IT Support IA

Procedimientos estándar para operar la startup con agentes IA. Todo lo marcado **HITL** requiere decisión/firma humana antes de continuar.

## 0. Convenciones

- **Workspace**: directorio raíz del repositorio (por ejemplo `~/Bruce IT Support IA`).
- **Verificación del stack**: `./scripts/verify-install.sh` (debe dar 0 FAIL).
- **Secretos**: solo en `.env` local (chmod 600) o gestor de secretos; nunca en git, informes ni prompts.
- **Agentes**: 117 en `.opencode/agents/`; invocar por rol (ej. "usá engineering-backend-architect…"). Mantener ≤ 119 activos.
- **Skills**: `security-audit` en `.opencode/skills/security-audit/`.
- **MCP**: `cve-mcp` configurado en `opencode.json`.
- **Idioma**: entregables en español rioplatense/neutro salvo pedido del cliente.
- **Nomenclatura de archivos**: `YYYY-MM-DD_cliente_tipo.ext` (ej. `2026-12-30_acme_informe.md`).

## 1. Cadencia operativa

### Diario (30 min)
1. Revisar bandeja de tickets/alertas (agentes Support/Research).
2. Verificar alertas CVE críticas del portafolio con `cve-mcp-server` (KEV/EPSS alto).
3. Actualizar estado de entregas activas en el runbook del cliente.
4. Escalar al fundador cualquier evento que requiera HITL.

### Semanal (60 min)
1. Pipeline de ventas: leads nuevos, propuestas enviadas, seguimientos.
2. Revisión de entregas activas: riesgos, bloqueos, fechas.
3. Correr `./scripts/verify-install.sh`.
4. Revisar consumo y coste LLM semanal.

### Mensual (2–3 h)
1. Generar y revisar informes mensuales de Ciber-Soporte.
2. Conciliar costes (OpenRouter, infra) y margen por cliente.
3. Emitir facturas/cobros.
4. Revisar KPIs y ajustar prioridades del mes siguiente.
5. Rotar/verificar accesos y secrets; actualizar backups.

### Trimestral
1. Auditoría interna del stack con `skillEvaluator quality-check` sobre skills/agentes modificados.
2. QBR con clientes Growth/Enterprise.
3. Revisión de precios, costes y licencias/upstream de forks.

## SOP-01 · Lead → llamada de diagnóstico

1. **Entrada**: formulario web/LinkedIn/referido. Registrar en CRM (hoja/DB) con: empresa, sector, tamaño, contacto, dolor, presupuesto estimado, urgencia.
2. **Calificación automática (Sales)**: puntuar 0–100 (urgencia, regulación/datos sensibles, tamaño, encaje con servicios, presupuesto).
3. **Llamada de 30 min (fundador HITL)**: confirmar dolor, alcance preliminar, próximo paso.
4. **Salida**: lead calificado → disparar SOP-02; lead no calificado → secuencia de nurturing.

## SOP-02 · Mini-scan y propuesta express

1. Solicitar al cliente documentación (arquitectura, stack, políticas) o acceso de solo lectura.
2. Convertir documentación con `markitdown`:
   ```bash
   markitdown cliente_arquitectura.pdf > docs/2026-12-30_acme_arquitectura.md
   ```
3. Consultar CVEs del stack declarado con las herramientas de `cve-mcp` (lookup/EPSS/KEV).
4. Redactar propuesta con plantilla (sección 10): alcance, fuera de alcance, hitos, precio, plazos, supuestos.
5. **HITL**: fundador revisa precio/alcance y envía.

## SOP-03 · Autorización de pentest y legal

**Antes de cualquier ejecución activa** (`strix`, escaneos, pruebas) se requiere:

- [ ] SOW firmado.
- [ ] NDA firmado.
- [ ] Carta de autorización firmada por apoderado del cliente.
- [ ] Lista exacta de dominios/IPs/repositorios autorizados.
- [ ] Ventana horaria y fecha de inicio/fin.
- [ ] Contacto de emergencia del cliente y del proveedor.
- [ ] Límites: sin DoS, sin ingeniería social sin acuerdo, sin datos reales de terceros.
- [ ] Entorno preferido: staging.

**Plantilla de carta de autorización** (completar y firmar):

```text
AUTORIZACIÓN DE PRUEBAS DE SEGURIDAD

Ciudad y fecha: ______________________

El/la abajo firmante, en representación de ____________________ (el "Cliente"),
autoriza a Bruce IT Support IA a realizar pruebas de seguridad sobre los siguientes
objetivos, dentro de la ventana indicada y con las limitaciones descritas:

Objetivos autorizados: ______________________________________________
Ventana: desde __________ hasta __________ (zona horaria __________)
Contacto de emergencia del Cliente: nombre, teléfono, email
Límites y exclusiones: ______________________________________________

Bruce IT Support IA se compromete a: (i) usar la información solo para el alcance
autorizado; (ii) no causar daño deliberado ni interrumpir servicios; (iii) informar
de inmediato hallazgos críticos; (iv) custodiar la información con confidencialidad.

Firma: ____________________  Nombre/cargo: ____________________
```

## SOP-04 · Ejecución de una auditoría completa

> Antes de empezar: carta de autorización firmada (SOP-03) y workspace del cliente separado.

1. **Preparar contexto**: crear carpeta `audits/<cliente>/<fecha>/`; copiar/convertir documentación con `markitdown`.
2. **Reconocimiento (fase 1)**: invocar la skill `security-audit` sobre el repo/alcance. Verificar `architecture.md` y `coverage-ledger.json`; correr `validate-coverage-ledger.cjs`.
3. **Caza guiada (fase 2)**: hunters por unidad del ledger; Support/Security agents con hooks de evidencia; enriquecer con `cve-mcp`.
4. **Pentest dinámico (opcional, autorizado)**: sobre staging.
   ```bash
   export STRIX_LLM="openrouter/z-ai/glm-5.3"
   export LLM_API_KEY="<key de OpenRouter>"
   strix --target ./staging-app
   ```
   Guardar resultados en `strix_runs/<run-name>` y revisar alcance/presupuesto.
5. **Validación (fases 3–4)**: verificadores frescos; `findings.json` validado con `validate-findings.cjs` contra `report-schema.json`.
6. **Verificación independiente (fase 5)**: re-verificar claims de fuente; los reemplazos materiales requieren otro verificador.
7. **Reporte (fase 6)**: derivar `REPORT.md`, `FINDINGS-DETAIL.md`, `NEEDS-VALIDATION.md`.
8. **QA**: `skillevaluator quality-check .opencode/skills/security-audit`; revisión del fundador (HITL).
9. **Entrega**: enviar informe + coordinar sesión de cierre; registrar métricas (horas, tokens, coste).

## SOP-05 · QA y entrega de informe

Checklist de entrega:
- [ ] Cada hallazgo confirmado tiene evidencia, pasos reproducibles y fix mínimo.
- [ ] Severidad justificada (CVSS/impacto) y enriquecida con EPSS/KEV si aplica.
- [ ] `findings.json` valida contra schema y ledger consistente.
- [ ] Sin secretos, IPs internas de clientes ni datos personales innecesarios en el informe.
- [ ] Resumen ejecutivo ≤ 2 páginas + plan de acción priorizado.
- [ ] Revisión HITL final del fundador.

Estructura del informe: `1) Resumen ejecutivo · 2) Alcance y metodología · 3) Hallazgos por severidad · 4) Plan de remediación · 5) Anexos técnicos y evidencia · 6) Limitaciones y validación necesaria`.

## SOP-06 · Ciber-Soporte mensual

1. **Alta del cliente**: inventario de activos/stack, contacto, SLA, accesos autorizados; guardar en runbook del cliente.
2. **Monitorización**: agentes Research consultan novedades CVE del stack (cve-mcp) y difunden candidatos.
3. **Triage**: calcular prioridad = exposición × severidad × EPSS/KEV × criticidad del activo.
4. **Notificación**: Starter resumen semanal + informe mensual; Growth/Enterprise alertas inmediatas para KEV/EPSS alto.
5. **Soporte N1/N2**: ticket con plantilla (síntoma, impacto, urgencia, activo, pasos); agentes proponen solución; cambios críticos requieren aprobación del cliente (HITL).
6. **Cierre mensual**: informe con CVEs nuevas/resueltas, parches aplicados, MTTR, disponibilidad, recomendaciones y horas humanas.
7. **Renovación**: revisar uso/valor con el cliente; proponer upgrade/downgrade.

## SOP-07 · Gestión de secretos y accesos

- Almacenar credenciales del cliente en gestor de secretos (o `.env` cifrado) y con mínimo privilegio (solo lectura por defecto).
- No pegar claves en prompts; usar variables de entorno (`{env:VAR}` en `opencode.json`).
- Rotar claves ante cualquier sospecha; revocar accesos al finalizar proyecto.
- `verify-install.sh` no debe mostrar valores de `.env`.

## SOP-08 · Incidentes y escalado

1. **Detectar**: alerta de monitorización, reporte de cliente o error del stack.
2. **Clasificar**: severidad 1 (brecha/caída grave) a 3 (menor).
3. **Contener**: activar protocolo con el cliente; no ejecutar acciones destructivas sin permiso.
4. **Erradicar y recuperar**: parchear, verificar, documentar.
5. **Comunicar**: el fundador (HITL) comunica al cliente; plazos y estado.
6. **Post-mortem** en 5 días: causa raíz, lecciones, acciones correctivas (sin culpabilizar).

## SOP-09 · Backup y continuidad

- Backups cifrados de configuraciones, runbooks y base de datos del CRM/monitorización (diarios, retención 30 días).
- Los repos de clientes se trabaja con ramas/entornos separados y nunca se commitean secretos.
- Guardar copia offline cifrada de credenciales maestras en gestor de secretos.
- Probar restauración trimestralmente.

## SOP-10 · Onboarding y offboarding de clientes

**Onboarding**: contrato firmado → cuenta/workspace en OpenRouter → runbook e inventario → accesos mínimos → kickoff (30 min) → definición de SLA y canal de comunicación → primer ciclo.

**Offboarding**: confirmar fecha → entregar informes finales y transferir accesos/activos → revocar credenciales → borrar datos según retención (90 días por defecto) → encuesta de salida → archivar caso.

## 10. Plantillas

### Propuesta express (estructura)
```markdown
# Propuesta — <Servicio> para <Cliente>
## Contexto y dolor detectado
## Alcance incluido (bullets verificables)
## Fuera de alcance
## Metodología y herramientas (security-audit-skill, cve-mcp, strix si aplica)
## Cronograma e hitos (D+1, D+5, D+10)
## Entregables
## Precio y forma de pago
## Supuestos y dependencias del cliente
## Validez de la oferta: 15 días
```

### Alta de cliente (formulario mínimo)
- Razón social, CUIT/RUT/CIF, contacto y facturación.
- Stack y activos (repos, dominios, cloud, endpoints).
- Datos sensibles tratados / regulación aplicable.
- Canal de soporte y horario; SLA contratado (Starter/Growth/Enterprise).
- Persona responsable de aprobar cambios (HITL del cliente).

### Definición de Done (DoD) de una auditoría
- Hallazgos verificados y validados contra schema.
- Informe revisado y aprobado por el fundador.
- Cliente recibió informe y sesión de cierre agendada/realizada.
- Métricas registradas (coste LLM, horas humanas, duración, calidad percibida).

### SLA orientativos
| Nivel | Starter | Growth | Enterprise |
|---|---|---|---|
| N1 (consultas/hardening) | < 1 día hábil | < 15 min hábiles | < 15 min hábiles |
| N2 (cambios/incidentes) | — | < 4 h | < 2 h |
| Informe mensual | 5 días hábiles | 3 días hábiles | 2 días hábiles |
| Auditoría | Express (one-off) | Express trimestral | Completa anual + staging trimestral |
