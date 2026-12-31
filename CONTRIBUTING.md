# Cómo contribuir

¡Gracias por querer sumar a Bruce IT Support IA! Este repositorio es la cara pública de la startup: documentación, diagramas, configuración del stack y scripts reproducibles.

## Antes de empezar

- Leé [README.md](README.md) y [docs/COMO_FUNCIONA.md](docs/COMO_FUNCIONA.md).
- Para reportar problemas o proponer mejoras, usá las [plantillas de issue](https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose).
- Para vulnerabilidades, seguí [SECURITY.md](SECURITY.md) (nunca abras un issue público).
- Al participar aceptás el [Código de Conducta](CODE_OF_CONDUCT.md).

## Flujo de trabajo

1. Abrí o comentá un issue describiendo el cambio (excepto mejoras triviales de documentación).
2. Creá una rama desde `main`:
   ```bash
   git switch -c docs/mi-mejora   # o fix/, feat/, chore/
   ```
3. Hacé cambios acotados y con foco en un solo tema.
4. Validá localmente:
   ```bash
   python3 scripts/check-repo.py
   python3 scripts/check-site.py
   python3 scripts/check-web.py
   for f in scripts/*.sh; do bash -n "$f"; done
   ./scripts/verify-install.sh   # si tocaste el stack o los scripts de instalación
   ```
5. Abrí un Pull Request completando la plantilla.

## Convenciones

- **Idioma**: español para documentación y textos de cara al cliente; inglés aceptable en código/términos técnicos.
- **Commits**: mensajes claros y en imperativo (`docs: agrega guía de autorización`, `fix: corrige enlace del README`). Conventional Commits es bienvenido.
- **Documentación**: tono profesional y directo; cualquier afirmación técnica debe poder rastrearse a una herramienta, prueba o documento.
- **Diagramas**: los SVG de `docs/assets/` se editan como texto y deben validar como XML (`python3 scripts/check-repo.py`).
- **Precios, alcance y legal**: cualquier cambio en [docs/NEGOCIO.md](docs/NEGOCIO.md), [docs/OPERACIONES.md](docs/OPERACIONES.md) o plantillas legales requiere revisión humana (HITL) y aprobación del fundador.

## Reglas de seguridad (no negociables)

- **No** incluir secretos, tokens, credenciales, `.env`, claves privadas ni datos personales o de clientes en commits, issues o capturas.
- No subir material confidencial de auditorías; `audits/`, `clientes/` y `strix_runs/` están ignorados por git a propósito.
- Las herramientas de seguridad (`strix`, `security-audit-skill`) solo se ejecutan sobre objetivos con autorización escrita.
- Si encontrás un secreto expuesto, avisá en privado antes de abrir un issue.

## Licencia

Al contribuir aceptás que tu aporte se publique bajo la [Licencia MIT](LICENSE) del proyecto. El contenido de terceros mantiene su licencia (ver [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)).
