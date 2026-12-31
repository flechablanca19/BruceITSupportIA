# Bruce IT Support IA — Página Web Interactiva

**URL publicada:** `https://flechablanca19.github.io/BruceITSupportIA/`

Esta es la landing page interactiva de **Bruce IT Support IA**, una agencia de ciberseguridad y soporte IT operada por agentes IA con supervisión humana. La página está optimizada para GitHub Pages (autohost) y incluye:

- Diseño responsive con modo claro/oscuro
- Autodiagnóstico interactivo (6 preguntas, resultados en tiempo real)
- Tarjetas de servicio con badges y enlaces a propuestas
- Sección FAQ collapsable
- Formulario de contacto con GitHub Issues
- Animaciones y transiciones suaves
- JSON-LD y metadatos SEO completos
- Open Graph y Twitter Cards para redes sociales

---

## 🛠️ Tecnologías

| Capa | Tecnología |
|---|---|
| **Estructura** | HTML5 semántico |
| **Estilos** | CSS personalizado con variables CSS (archivo `assets/site.css`) |
| **Interactividad** | JavaScript vanilla (`assets/site.js`) |
| **SEO** | JSON-LD incrustado, meta tags Open Graph, Twitter Cards |
| **Hosting** | GitHub Pages (branch `main`, folder `/(root)` o `/web`) |

---

## 📁 Estructura de la web

```text
web/
├── index.html          # Página principal (SPA de una sola vista)
├── README.md           # Este archivo — documentación de despliegue
├── startup-onepager.html  # One-pager visual para compartir
├── .gitignore
├── .htaccess           # Redirecciones y configuración del servidor
├── assets/
│   ├── site.css        # Estilos con variables de marca
│   ├── site.js         # JavaScript interactivo (formulario, autodiagnóstico)
│   ├── logo.svg        # Isotipo BRUCE (favicon y branding)
│   ├── banner-bruce.svg # Banner del README principal
│   ├── arquitectura.svg   # Diagrama técnico
│   ├── flujo-cliente.svg  # Flujo de 6 etapas
│   ├── organigrama-agentes.svg # Organigrama
│   ├── roadmap-90-dias.svg # Plan de 90 días
│   ├── ingresos.svg      # Proyección de ingresos
│   ├── social-preview.png # Imagen 1280×640 para compartir
│   ├── bruce-proteccion-blanco.png # Logo claro
│   └── bruce-proteccion-oscuro.png # Logo oscuro
```

---

## 🚀 Despliegue en GitHub Pages (autohost)

### Opción A: Desplegar desde el repositorio raíz

1. Asegurate de tener el `index.html` y la carpeta `assets/` en el directorio raíz del repositorio (o en `/web` si configuras el branch source).
2. Ve a **Settings → Pages** en GitHub.
3. Source: `Branch: main` / `Folder: /(root)` (dejar en root).
4. El sitio quedará disponible en `https://<tu-usuario>.github.io/<repo>/`.

### Opción B: Desplegar desde la carpeta `/web`

1. En **Settings → Pages**, seleccionar:
   - Source: `Branch: main` / `Folder: /web`
2. El sitio quedará en `https://flechablanca19.github.io/BruceITSupportIA/`.
3. **Importante:** El `.htaccess` en `/web/` ya incluye redirecciones para que los enlaces internos funcionen correctamente.

### URL canónica

El sitio está configurado con canonical en `<head>`:

```html
<link rel="canonical" href="https://flechablanca19.github.io/BruceITSupportIA/">
```

---

## 🎨 Branding y diseño

### Paleta de colores (CSS variables)

Definidas en `assets/site.css` --root:

| Variable | Valor | Uso |
|---|---|---|
| `--brand` | `#E02878` | Magenta principal (enlaces, botones) |
| `--brand-dark` | `#BE185D` | Morado oscuro (hover) |
| `--navy` | `#101828` | Azul navy (fondo, encabezados) |
| `--ink` | `#101828` | Color de texto principal |
| `--bg` | `#F8F8F8` | Fondo general |
| `--card` | `#FFFFFF` | Tarjetas y cards |
| `--mint` | `#0E9F6E` | Verde secundario (estados positivos) |
| `--amber` | `#D97706` | Ámbar (advertencias) |

### Logos y assets

- `assets/logo.svg` — Isotipo cuadrado (usado como `favicon` y `og:logo`)
- `assets/banner-bruce.svg` — Banner del README (no usar en la web, solo en README.md principal)
- `assets/social-preview.png` — 1280×640 para compartir en redes
- `assets/bruce-proteccion-oscuro.png` — Para fondos oscuros
- `assets/bruce-proteccion-blanco.png` — Para fondos claros

---

## 📦 Scripts y validaciones

Los scripts del repositorio validan el estado de la web:

```bash
# Validar JSON, SVG, enlaces y secretos
python3 scripts/check-repo.py

# Validar docs/ y web/ (anclas, recursos, JSON-LD)
python3 scripts/check-site.py

# Validar paquete web (20 archivos, HTML, anclas)
python3 scripts/check-web.py

# Prueba de humo HTTP (servir web/ en local)
python3 scripts/check-web.py --smoke

# Sintaxis Bash
bash -n scripts/*.sh

# Compilación Python
py_compile scripts/*.py
```

El workflow pasa todas las validaciones above antes de cada push a `main`.

---

## ⚙️ Configuración del formulario de autodiagnóstico

El formulario en `index.html#autodiagnostico` usa JavaScript vanilla (`site.js`) para:

1. Validar las 6 preguntas en tiempo real
2. Calcular un score de exposición (0-12)
3. Mostrar un nivel (Baja/Media/Alta)
4. Mostrar un servicio sugerido
5. Permitir copiar un resumen para pegarlo en un issue de GitHub
6. Enviar al usuario a la página de selección de proposals

Los datos se procesan completamente en el navegador — **no se envían** ni se guardan en el servidor.

---

## 📄 Metadatos SEO

La página incluye JSON-LD estructurado (`<script type="application/ld+json">`) con:

- `Organization` — Bruce IT Support IA
- `WebSite` — Página web con datos de contacto y servicios
- `Service` — 5 servicios: Auditoría Express, Auditoría Completa, Ciber-Soporte, Evaluación de Agentes IA, Taller IA segura
- `FAQPage` — 6 preguntas frecuentes
- `sameAs` — Enlace al repositorio de GitHub

Los meta tags Open Graph y Twitter Cards aseguran que el contenido se vea bien al compartirse:

```html
<meta property="og:title" content="Bruce IT Support IA — Ciberseguridad y soporte IT con evidencia verificable">
<meta property="og:description" content="Auditorías verificadas, Ciber-Soporte mensual y evaluación de agentes IA. Precios a solicitud.">
<meta property="og:image" content="https://flechablanca19.github.io/BruceITSupportIA/assets/social-preview.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:image" content="https://flechablanca19.github.io/BruceITSupportIA/assets/social-preview.png">
```

---

## 🔧 Personalización

### Cambiar colores

Modificar las variables CSS en `assets/site.css` --root. Los colores principales son:

- `--brand: #E02878` (magenta principal)
- `--navy: #101828` (azul navy)
- `--ink: #101828` (texto)

### Agregar nuevos servicios

En `index.html`, añadir un nuevo `article.service-card` dentro de `<div class="services-grid">` siguiendo el mismo patrón. Cada card tiene:

- `.badge` — etiqueta "One-off" o "Suscripción"
- `.service-foot` — plazo y enlace a issue de plantilla

### Modificar el formulario de autodiagnóstico

Editar `index.html#autodiagnostico` para:

- Agregar/quitar preguntas (fieldset.question)
- Cambiar los rangos de score y niveles
- Modificar la lógica en `site.js` (la función `calcularDiagnostico`)

### Cambiar la imagen social

Reemplazar `assets/social-preview.png` por una nueva imagen 1280×640. La URL canónica es `https://flechablanca19.github.io/BruceITSupportIA/assets/social-preview.png`.

---

## 📦 Scripts relacionados

| Script | Propósito |
|---|---|
| `scripts/check-repo.py` | Valida JSON, SVG, enlaces, secretos (167 archivos) |
| `scripts/check-site.py` | Valida docs/ y web/ (anclas, recursos, JSON-LD) |
| `scripts/check-web.py` | Valida paquete web (20 archivos) |
| `scripts/check-web.py --smoke` | Prueba HTTP sirviendo web/ en local |
| `bash -n scripts/*.sh` | Sintaxis de scripts Bash |
| `py_compile scripts/*.py` | Compilación Python |

---

## 📜 Licencia

El contenido propio de esta página (documentación, código HTML/CSS/JS, diagramas SVG) se publica bajo **Licencia MIT**. Las herramientas y repositorios de terceros conservan sus propias licencias; ver `THIRD_PARTY_LICENSES.md`.

Los issues de GitHub son públicos: **no incluir credenciales ni datos de clientes** en los formularios.

---

## 📡 URLs útiles

| Recurso | URL |
|---|---|
| **Sitio publicado** | `https://flechablanca19.github.io/BruceITSupportIA/` |
| **Repositorio GitHub** | `https://github.com/flechablanca19/BruceITSupportIA` |
| **Issues / Propuestas** | `https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose` |
| **API JSON-LD** | `https://flechablanca19.github.io/BruceITSupportIA/index.html` (incrustado en head) |
| **Social preview** | `https://flechablanca19.github.io/BruceITSupportIA/assets/social-preview.png` |
| **Favicon** | `https://flechablanca19.github.io/BruceITSupportIA/assets/logo.svg` |

---

## 🛠️ Desarrollo local

```bash
# 1. Clonar el repositorio
git clone https://github.com/flechablanca19/BruceITSupportIA.git
cd BruceITSupportIA

# 2. Servir la carpeta web/ en local (usando Python)
python3 -m http.server 8000 --directory web/

# 3. Abrir en navegador
open http://localhost:8000

# 4. Validar el repositorio
python3 scripts/check-repo.py
python3 scripts/check-site.py
python3 scripts/check-web.py --smoke
```

Los cambios en `web/` se reflejan al hacer push a `main` y el workflow de CI se ejecuta automáticamente.