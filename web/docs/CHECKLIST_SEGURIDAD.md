# Checklist de seguridad 2026 para empresas y estudios profesionales

Una guía práctica para revisar lo mínimo indispensable antes de un incidente, una exigencia de cliente enterprise o una auditoría formal. No reemplaza una auditoría: sirve para ordenar prioridades y detectar brechas evidentes.

> **Cómo usarla:** respondé cada casilla con **Sí / No / No sé**. Cada “No” o “No sé” es una conversación pendiente. Si querés una lectura independiente, podés pedir una propuesta en [el formulario de solicitud](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose) o empezar por el [autodiagnóstico interactivo](../index.html#autodiagnostico).

## 1. Identidad, accesos y dispositivos

- [ ] **MFA obligatorio** en correo, GitHub, nube, proveedor de dominio y herramientas críticas.
- [ ] **Cuentas compartidas eliminadas** o reemplazadas por usuarios nominales con permisos mínimos.
- [ ] **Inventario de accesos** actualizado: quién entra a qué, con qué rol y desde qué dispositivo.
- [ ] **Altas y bajas** de personal o proveedores ejecutadas el mismo día.
- [ ] **Gestor de contraseñas** para el equipo; sin credenciales en hojas, chats ni repositorios.
- [ ] **Claves y tokens rotados** si estuvieron expuestos o pertenecieron a alguien que ya no está.

## 2. Aplicaciones, código y dependencias

- [ ] **Control de versiones y revisión de cambios** obligatoria antes de desplegar a producción.
- [ ] **Dependencias inventariadas** y con proceso mensual de actualización/parcheo.
- [ ] **Alertas de vulnerabilidades (Dependabot, Renovate o equivalente)** activas en todos los repositorios.
- [ ] **Secretos fuera del código**: variables de entorno o gestor de secretos, nunca en commits ni archivos `.env` versionados.
- [ ] **Validación de entradas y autorización por recurso** revisada en endpoints sensibles (pagos, administración, datos personales).
- [ ] **Entornos separados** (desarrollo, staging, producción) con credenciales y datos distintos.

## 3. Infraestructura, backups y continuidad

- [ ] **Backups automáticos** de bases de datos, configuraciones y documentos críticos.
- [ ] **Restauración probada** al menos una vez en los últimos 90 días.
- [ ] **Acceso a backups protegido** con MFA y permisos separados del entorno productivo.
- [ ] **Parches del sistema operativo y contenedores** al día, con ventana de mantenimiento definida.
- [ ] **Monitoreo básico** de disponibilidad, errores y certificados expirantes.
- [ ] **Proveedor de dominio, DNS y nube** con MFA, alertas de facturación y contacto de recuperación actualizado.

## 4. Datos, privacidad y cumplimiento

- [ ] **Inventario de datos personales** y regulados: dónde viven, quién los ve y por cuánto tiempo se conservan.
- [ ] **Política de retención y borrado** aplicada a clientes, prospectos, backups y herramientas internas.
- [ ] **Cifrado en tránsito y en reposo** verificado en los sistemas que guardan datos sensibles.
- [ ] **Acceso de soporte y proveedores** documentado, con mínimo privilegio y registro de actividad.
- [ ] **Procedimiento de respuesta a incidentes** escrito: quién lidera, a quién se avisa y en qué plazo.
- [ ] **Canal claro de divulgación responsable** para clientes o investigadores que reporten un problema.

## 5. Agentes IA, automatizaciones e integraciones

- [ ] **Inventario de agentes, bots y automatizaciones** con acceso a sistemas o datos de la empresa.
- [ ] **Permisos acotados** a la tarea real de cada agente; sin claves humanas ni acceso administrativo innecesario.
- [ ] **Human in the Loop** definido para cambios críticos, pagos, publicación de contenido y comunicación con clientes.
- [ ] **Registro de acciones** (logs) y posibilidad de frenar o revocar un agente en minutos.
- [ ] **Evaluación de calidad y seguridad** antes de poner un agente en producción con clientes.
- [ ] **Datos de clientes fuera de herramientas de desarrollo**, tiers gratuitos o prompts sin guardrails.

## 6. Clientes enterprise y continuidad comercial

- [ ] **Cuestionario de seguridad** y evidencias listas para responder sin armar todo desde cero.
- [ ] **Plan de remediación priorizado** con responsable y fecha para los riesgos altos.
- [ ] **Contacto técnico y ejecutivo** definido del lado del cliente y del proveedor.
- [ ] **Revisión periódica** de riesgos, accesos y cambios de arquitectura (al menos trimestral).

## Cómo interpretar el resultado

| Situación | Siguiente paso razonable |
|---|---|
| La mayoría son “Sí” | Sostener la higiene con acompañamiento mensual y una revisión periódica |
| Varios “No sé” | Empezar por un diagnóstico acotado para convertir dudas en evidencia |
| Un “No” en accesos, backups o datos sensibles | Priorizar esa brecha antes de cualquier proyecto nuevo |

## Recursos relacionados

- [Landing comercial y autodiagnóstico](../index.html)
- [Ejemplo de informe de auditoría (sintético)](EJEMPLO_INFORME.md)
- [Programa piloto](PROGRAMA_PILOTO.md)
- [Cómo funciona Bruce IT Support IA](https://github.com/flechablanca19/BruceITSupportIA/blob/main/docs/COMO_FUNCIONA.md)
- [Política de seguridad](https://github.com/flechablanca19/BruceITSupportIA/blob/main/SECURITY.md)

> **Nota:** esta checklist es orientativa y no constituye asesoramiento legal, regulatorio ni una garantía de cumplimiento. Los precios y condiciones de los servicios se comparten a solicitud mediante un issue en GitHub.
