# Ejemplo de informe de auditoría (sintético)

> **Aviso:** este documento es una muestra ilustrativa creada con datos **100% ficticios**. No corresponde a un cliente real, no describe una auditoría ejecutada y no debe usarse como evidencia de un sistema real. Sirve para mostrar la estructura, el nivel de detalle y el tipo de decisiones que recibe un cliente al finalizar una **Auditoría Completa**.

## Datos del ejemplo

| Campo | Valor ficticio |
|---|---|
| Cliente | Estudio Contable Sur (ficticio) |
| Alcance | Aplicación web de gestión de clientes + API de pagos + entorno AWS de staging |
| Fecha | Día D+20 |
| Modalidad | Auditoría Completa con pentest autorizado en staging |
| Responsable HITL | Fundador de Bruce IT Support IA |

## 1. Resumen ejecutivo

El sistema relevado presenta **un riesgo crítico y uno alto** que conviene cerrar antes de habilitar nuevas integraciones con clientes enterprise. Los controles base de gestión de accesos y respaldo son razonables, pero hoy no existe evidencia de que un atacante con acceso a un usuario de bajo privilegio no pueda escalar hacia datos de facturación.

| Severidad | Cantidad | Tiempo sugerido de corrección |
|---|---:|---|
| Crítica | 1 | 72 horas |
| Alta | 1 | 7 días |
| Media | 2 | 30 días |
| Baja / observaciones | 1 | Próximo ciclo |

**Decisión recomendada:** aprobar el plan de remediación de los hallazgos críticos y altos, y ejecutar un re-test acotado antes de cerrar la entrega.

## 2. Alcance y metodología

- Revisión source-first de la aplicación principal y de la configuración de infraestructura entregada.
- Enriquecimiento de dependencias con inteligencia CVE (CVSS, EPSS y KEV).
- Pruebas dinámicas autorizadas únicamente sobre el entorno de staging, dentro de la ventana acordada.
- Validación adversarial de cada candidato y verificación independiente antes de confirmarlo.
- Revisión humana final de severidad, redacción y recomendaciones.

**Fuera de alcance:** cuentas de correo corporativo, dispositivos de empleados y proveedores externos no incluidos en la autorización escrita.

## 3. Hallazgos

### H-01 · Control de acceso insuficiente en endpoint de facturación (Crítica)

- **Escenario:** un usuario autenticado con rol `operador` puede consultar facturas de otros clientes modificando el identificador en la solicitud.
- **Evidencia ilustrativa:** la API valida la sesión, pero no verifica que el recurso solicitado pertenezca al cliente del usuario.
- **Impacto:** exposición de datos personales y de facturación; posible incumplimiento de obligaciones de confidencialidad con clientes.
- **Fix mínimo propuesto:** autorización a nivel de objeto en el endpoint, prueba automatizada de regresión y revisión de logs para descartar accesos previos.
- **Esfuerzo estimado:** 1–2 días de desarrollo + verificación.
- **Responsable sugerido:** backend + QA.

### H-02 · Dependencia con vulnerabilidad conocida y explotación activa (Alta)

- **Escenario:** una librería de terceros usada en el panel administrativo está en una versión vulnerable y figura en catálogos de explotación activa.
- **Evidencia ilustrativa:** versión declarada en el lockfile y ausencia de alerta de actualización en el repositorio.
- **Impacto:** ejecución remota de código o acceso no autorizado si el panel queda expuesto a Internet.
- **Fix mínimo propuesto:** actualizar a la versión parcheada, revisar compatibilidad y agregar alerta automática de dependencias.
- **Esfuerzo estimado:** 4–8 horas + pruebas de regresión.
- **Responsable sugerido:** backend + DevOps.

### H-03 · Agente IA con permisos más amplios que su tarea (Media)

- **Escenario:** un agente de atención al cliente puede leer archivos de configuración y ejecutar consultas de escritura sobre la base de datos, aunque su tarea solo requiere consultas de lectura.
- **Evidencia ilustrativa:** configuración del agente y credenciales asociadas al entorno de staging.
- **Impacto:** una instrucción maliciosa o un error podría modificar datos o ampliar la superficie de ataque.
- **Fix mínimo propuesto:** separar credenciales por agente, limitar a solo lectura y agregar aprobación humana para acciones de escritura.
- **Esfuerzo estimado:** 1 día de configuración + prueba de aislamiento.
- **Responsable sugerido:** responsable de automatización + seguridad.

### H-04 · Backups sin prueba de restauración reciente (Media)

- **Escenario:** existen backups automáticos, pero no hay registro de una restauración completa en los últimos 90 días.
- **Evidencia ilustrativa:** configuración del servicio de backup y ausencia de runbook de recuperación.
- **Impacto:** ante un ransomware, corrupción o borrado accidental, la recuperación podría demorar más de lo tolerado por el negocio.
- **Fix mínimo propuesto:** documentar y ejecutar una restauración de prueba en un entorno aislado; registrar tiempo de recuperación y validar integridad.
- **Esfuerzo estimado:** 1 día de operación + documentación.
- **Responsable sugerido:** DevOps + responsable de continuidad.

### O-01 · Señal de higiene: inventario de accesos desactualizado (Observación)

Hay tres cuentas de exempleados que conservan acceso de lectura a un panel interno. No se encontró evidencia de uso indebido, pero conviene revocarlas y mantener una revisión trimestral.

## 4. Plan de remediación priorizado

| Orden | Hallazgo | Acción | Plazo | Criterio de cierre |
|---:|---|---|---|---|
| 1 | H-01 | Autorización por objeto + pruebas de regresión | 72 h | Re-test sin acceso cruzado |
| 2 | H-02 | Actualizar dependencia + alertas automáticas | 7 días | Versión parcheada en producción |
| 3 | H-03 | Permisos mínimos para el agente IA | 7 días | Prueba de aislamiento aprobada |
| 4 | H-04 | Restauración de prueba documentada | 30 días | Informe de recuperación firmado |
| 5 | O-01 | Revocar accesos y calendarizar revisión | Próximo ciclo | Inventario actualizado |

## 5. Entregables asociados

- Informe ejecutivo para dirección.
- Informe técnico con evidencia reproducible y fix mínimo.
- Matriz de priorización y plan de remediación.
- Sesión de cierre de 30–45 minutos.
- Re-test de los hallazgos críticos y altos, si el alcance lo incluye.

## 6. Limitaciones y siguiente paso

Esta muestra es sintética y no contiene datos reales. Una auditoría real incluye alcance firmado, autorización escrita para pruebas activas, evidencia verificable y revisión humana antes de la entrega. Los hallazgos aquí presentados no deben citarse como casos reales ni como vulnerabilidades de un sistema existente.

¿Querés ver cómo se aplicaría a tu operación? [Solicitá una propuesta](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose) o revisá la [checklist de seguridad](CHECKLIST_SEGURIDAD.md).
