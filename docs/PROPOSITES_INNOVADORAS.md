# 10 Propuestas Innovadoras para Bruce IT Support IA

## 1. Landing page comercial completa (`docs/index.html`)
**Descripción:** Página web corporativa autocontenida que vende los servicios de Bruce IT Support IA. Incluye hero section con CTA principal, sección de señales de riesgo, descripción de servicios con badges "One-off" y "Suscripción", sección "Por qué elegimos", metodología de 6 pasos, entregables, diferenciadores, autodiagnóstico interactivo, FAQ, y sección final de solicitud de propuesta. Todos los precios están fuera del repositorio ("a solicitud" mediante issue en GitHub). La página es totalmente responsive, usa la paleta de marca magenta `#E02878`, navy `#101828`, blanco y derivados, y está optimizada para conversión con formularios client-side, badges de confianza y esquema JSON-LD para SEO.

**Archivos nuevos:** `docs/index.html`, `docs/assets/site.css`, `docs/assets/site.js`

---

## 2. Herramienta de generación de packets de propuesta local (`scripts/nuevo-cliente.py`)
**Descripción:** Script en Python que genera un packet local de propuesta y onboarding en `propuestas/` (ignorado por git). Crea `propuesta.md`, `autorizacion-pruebas.md`, `kickoff.md` y `README.md` para un cliente y servicio dados. No envía nada a Internet, no usa dependencias externas y completa los precios localmente a partir de `PRECIOS.local.md` con revisión humana (HITL). Ideal para el equipo cuando un cliente solicita una propuesta: se genera el packet, se completan los precios localmente y se comparte el resumen por issue público.

**Uso:** `python3 scripts/nuevo-cliente.py --cliente "Estudio XYZ" --servicio "Auditoría Express"`

**Archivo nuevo:** `scripts/nuevo-cliente.py`

---

## 3. Validador integral del sitio web (`scripts/check-site.py`)
**Descripción:** Script de validación que chequea HTML bien formado, anclas internas con destino existente, recursos locales (CSS, JS, imágenes) existentes, JSON-LD válido, elementos críticos de conversión, SEO y accesibilidad. Valida tanto la landing page (`docs/index.html`) como todos los HTML en `docs/`. Detecta IDs duplicados, recursos rotos, JSON-LD inválido, metas faltantes, CTA de issue ausentes y menciones prohibidas a segmentos PYME/SMB o precios públicos en la landing.

**Uso:** `python3 scripts/check-site.py`

**Archivo nuevo:** `scripts/check-site.py`

---

## 4. Checklist de seguridad empresarial (`docs/CHECKLIST_SEGURIDAD.md`)
**Descripción:** Guía práctica para que empresas y estudios profesionales revisen lo mínimo indispensable antes de un incidente, una exigencia de cliente enterprise o una auditoría formal. Tiene 6 categorías (identidad/accesos, aplicaciones/código, infraestructura/backups, datos/privacidad, agentes IA/automatizaciones, clientes enterprise/continuidad). Cada casilla es "Sí / No / No sé". Cada "No" o "No sé" es una conversación pendiente. Sirve para ordenar prioridades y detectar brechas evidentes sin reemplazar una auditoría completa.

**Formato:** Markdown con casillas de verificación, interpretación de resultados y recursos relacionados.

**Archivo nuevo:** `docs/CHECKLIST_SEGURIDAD.md`

---

## 5. Ejemplo sintético de informe de auditoría (`docs/EJEMPLO_INFORME.md`)
**Descripción:** Muestra ilustrativa de la estructura de un informe de auditoría real, con datos 100% ficticios. No corresponde a un cliente real ni describe una auditoría ejecutada. Sirve para mostrar el nivel de detalle, tipo de decisiones que recibe un cliente y la estructura (resumen ejecutivo, hallazgos por severidad, plan de remediación priorizado, entregables). Incluye hallazgos ficticios H-01 a H-04 y O-01, con severidad Crítica/Alta/Media/Baja, evidencias ilustrativas y fixes mínimos propuestos. Tiene sección de limitaciones explícitas para que no se cite como caso real.

**Archivo nuevo:** `docs/EJEMPLO_INFORME.md`

---

## 6. Detalle del programa piloto (`docs/PROGRAMA_PILOTO.md`)
**Descripción:** Documento que detalla las condiciones del programa piloto de 3 cupos para Auditoría Express. Incluye qué incluye (alcance, entregables, plazos), qué no incluye, cómo postularse (usando el formulario de issue público pero sin datos confidenciales), y qué sucede después del piloto. Las condiciones preferenciales y los importes no se publican en el repositorio: se comparten a solicitud mediante issue en GitHub o en un canal privado con NDA.

**Archivo nuevo:** `docs/PROGRAMA_PILOTO.md`

---

## 7. Optimización SEO y configuración de publicación (`docs/robots.txt`, `docs/sitemap.xml`, `docs/.nojekyll`)
**Descripción:** Conjunto de archivos de configuración para motores de búsqueda y GitHub Pages. `robots.txt` permite rastreo total y referencia el sitemap. `sitemap.xml` incluye la landing y el one-pager con prioridades y frecuencias de actualización. `.nojekyll` evita que Jekyll procese los archivos SVG/HTML en la raíz, necesario para que GitHub Pages sirva los archivos tal como están. Juntas, estas configuraciones mejoran el indexado, la social preview en LinkedIn/Twitter y la descubribilidad del sitio comercial.

**Archivos nuevos:** `docs/robots.txt`, `docs/sitemap.xml`, `docs/.nojekyll`

---

## 8. Identidad visual mejorada con CSS/JS propio (`docs/assets/site.css`, `docs/assets/site.js`)
**Descripción:** Hoja de estilo CSS personalizada y JavaScript interactivo para la landing page. El CSS usa variables de la paleta de marca (magenta `#E02878`, navy `#101828`, blanco `#F8F8F8`, derivados `#9D174D`, `#BE185D`, `#F472B6`, `#F9A8D4`). Incluye header sticky, hero grid responsivo, cards de servicios, diferenciadores, timeline, diagnostic form con progreso, resultados client-side, CTA a issue,FAQ accordion, y responsivo completo breakpoints (980, 900, 720, 420px). El JS maneja elevación de header, navegación móvil, diagnóstico interactivo 100% client-side (no envía datos), progreso, cálculo de nivel de exposición, sugerencia de servicio con enlace a issue, y botón de copiar resumen. Ambos archivos pasan el validador `check-site.py`.

**Archivos nuevos:** `docs/assets/site.css`, `docs/assets/site.js`

---

## 9. Diagnóstico interactivo mejorado con UX fluida
**Descripción:** La sección `Autodiagnóstico` en la landing page (`index.html#autodiagnostico`) fue mejorada con una experiencia de usuario fluida: indicador de progreso visual (barra + contador), validación en tiempo real al cambiar respuestas, botón deshabilitado hasta completar todas las respuestas, resultado orientativo generado completamente en el navegador (ningún dato sale del navegador), nivel de exposición (baja/media/alta), servicio sugerido con nombre y descripción, y botón "Solicitar propuesta" que crea automáticamente el título correcto en el issue de GitHub (`[Solicitud] Nombre del servicio`). El resumen se puede copiar al portapapeles con un clic. Todo funciona sin backend, 100% en el navegador del cliente.

**Integración:** Forma parte del `docs/index.html` (propuesta #1) pero merece resalto propio por su complejidad y utilidad comercial.

**Archivos:** Incluidos en `docs/index.html`, `docs/assets/site.js`

---

## 10. Integración completa con el flujo GitHub Issues
**Descripción:** Actualización completa de todas las plantillas y configuración de GitHub para que el flujo de solicitud de servicios sea transparente y profesional. Incluye: plantilla `solicitud-auditoria.yml` con 6 campos (empresa, servicio, contexto, stack, urgencia, contacto) y 2 confirmaciones obligatorias (issue público, prueba activa requiere contrato/NDA); config `config.yml` con enlace de consulta privada; plantillas `bug_report.yml` y `mejora.yml`; plantilla `pull_request_template.md` con checklist de validación; descripción del repositorio y topics actualizados sin menciones PYME ni precios públicos; y `PUBLICACION_GITHUB.md` como checklist para cada push a `main`. El flujo completo: cliente usa el formulario público → issue creado → Bruce IT Support IA responde en 2 días hábiles → si hay interés, se coordina NDA/autorización por canal privado → se entrega propuesta y precios en issue cerrado o canal privado.

**Archivos:** `.github/ISSUE_TEMPLATE/*.yml`, `.github/pull_request_template.md`, `.github/workflows/ci.yml`, `docs/PUBLICACION_GITHUB.md`, descripción y topics del repositorio
