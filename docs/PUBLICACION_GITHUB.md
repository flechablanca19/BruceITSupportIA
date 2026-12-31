# Publicación en GitHub — checklist de presentación

El repositorio es la primera forma de acercamiento de un cliente. Esta guía resume la configuración recomendada para que la página de GitHub comunique profesionalismo desde el primer scroll.

## 1. Metadatos del repositorio

| Campo | Valor recomendado |
|---|---|
| **Nombre** | `Bruce IT Support IA` |
| **Descripción** | Ciberseguridad y soporte IT de nivel enterprise para empresas y estudios profesionales: auditorías verificadas y Ciber-Soporte mensual operados por agentes IA + supervisión humana. |
| **Sitio web** | Dejar vacío hasta tener landing propia (o enlazar el one-pager publicado) |
| **Topics** | `cybersecurity`, `it-support`, `ai-agents`, `opencode`, `openrouter`, `security-audit`, `mcp`, `terraform`, `business`, `latam`, `spain` |
| **Visibilidad** | Pública |
| **Issues** | Activados (formulario de solicitud de auditoría) |
| **Discussions** | Activadas (opcional, para consultas de comunidad) |
| **Wiki / Projects** | Desactivados (la documentación vive en `docs/`) |

### Configurarlo desde la web

**Settings → General**: completar descripción y topics. **Settings → Social preview**: subir `docs/assets/social-preview.png` (1280×640).

### Configurarlo por API (con un token con scope `repo`)

```bash
curl -X PATCH \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/flechablanca19/BruceITSupportIA \
  -d '{
    "description": "Ciberseguridad y soporte IT de nivel enterprise para empresas y estudios profesionales: auditorías verificadas y Ciber-Soporte mensual operados por agentes IA + supervisión humana.",
    "homepage": "",
    "has_issues": true,
    "has_discussions": true,
    "has_wiki": false,
    "has_projects": false
  }'
```

Topics (endpoint aparte):

```bash
curl -X PUT \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/flechablanca19/BruceITSupportIA/topics \
  -d '{"names":["cybersecurity","it-support","ai-agents","opencode","openrouter","security-audit","mcp","terraform","business","latam","spain"]}'
```

La **social preview** se sube a mano desde la web (Settings → Social preview), porque la API de GitHub no permite cargarla.

### Identidad visual

- **Logos oficiales**: `docs/assets/bruce-proteccion-{oscuro,blanco}.png` y `docs/assets/bruce-forense-{oscuro,blanco}.png` (usa la variante `blanco` sobre fondos oscuros y `oscuro` sobre fondos claros).
- **Isotipo**: `docs/assets/logo.svg` (favicon del one-pager y avatares).
- **Paleta**: magenta `#E02878`, azul marino `#101828`, blanco `#F8F8F8` y negro `#000008`.
- La carpeta fuente `logo BRUCE/` **no se versiona** (está en `.gitignore`); si se actualizan los logos, copiá solo los PNG finales a `docs/assets/` y regenerá banner y social preview.

## 2. Qué ve el cliente al entrar

1. **Banner** con propuesta de valor y métricas clave.
2. **Badges**: licencia, documentación, agentes, stack, pilotos y CI.
3. **Oferta clara** y **precios a solicitud** mediante issue en GitHub.
4. **Gráficos**: flujo del cliente, arquitectura y organigrama de agentes.
5. **Señales de confianza**: política de seguridad, licencias, CI, código de conducta y changelog.
6. **Llamado a la acción**: formulario de issue para pedir diagnóstico.

## 3. Checklist antes de cada push a `main`

- [ ] `python3 scripts/check-repo.py` pasa sin errores.
- [ ] `bash -n scripts/*.sh` sin errores.
- [ ] No hay `.env`, tokens ni datos de clientes en el diff (`git status` y `git diff --cached`).
- [ ] Los precios no se publican en el repo: figuran como "a solicitud" con enlace al formulario de issue y el detalle local queda fuera de git (`PRECIOS.local.md`).
- [ ] Los archivos nuevos están enlazados desde `README.md` o `docs/README.md`.
- [ ] Los cambios de alcance, precio o legales fueron aprobados por el fundador (HITL).

## 4. Operación del repositorio

- Las etiquetas usadas por las plantillas (`solicitud`, `triage`, `bug`, `mejora`) deben existir; los issues de solicitud entran con `solicitud` y `triage`.
- Las respuestas a solicitudes se hacen en el issue público sin pedir información confidencial; el pasaje a un canal privado se coordina por GitHub.
- Las vulnerabilidades **nunca** se atienden en issues públicos: derivar a [SECURITY.md](../SECURITY.md).
- El CI (`.github/workflows/ci.yml`) valida enlaces, JSON, SVG, YAML, secretos y sintaxis de scripts en cada push y PR.

## 5. Publicación inicial (referencia)

```bash
# En este workspace (ya inicializado)
git status
git push -u origin main
```

Si se recrea desde cero:

```bash
git init -b main
git add -A
git commit -m "feat: versión pública inicial de Bruce IT Support IA"
git remote add origin https://github.com/flechablanca19/BruceITSupportIA.git
git push -u origin main
```
