#!/usr/bin/env python3
"""Valida el paquete web/ listo para publicar en cualquier nube.

Chequea:
  1. Archivos mínimos del paquete y dimensiones de la vista previa social.
  2. HTML sin IDs duplicados, anclas rotas ni recursos locales faltantes.
  3. Metadatos SEO/Open Graph/Twitter, JSON-LD válido y elementos críticos.
  4. Coherencia de marca visible (IT Support IA), sin precios públicos.
  5. Enlaces relativos de web/docs/*.md y web/README.md existentes.
  6. SVG del paquete bien formados.

Uso:
  python3 scripts/check-web.py           # validación estática
  python3 scripts/check-web.py --smoke   # validación + prueba HTTP real del paquete
"""
from __future__ import annotations

import functools
import http.server
import json
import os
import re
import struct
import sys
import threading
import urllib.error
import urllib.request
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parent.parent
WEB = ROOT / "web"
LANDING = WEB / "index.html"
ONEPAGER = WEB / "startup-onepager.html"
SNAPSHOT = WEB / "assets" / "social-preview.png"

REQUIRED_FILES = [
    "index.html",
    "startup-onepager.html",
    "README.md",
    ".htaccess",
    ".gitignore",
    "assets/site.css",
    "assets/site.js",
    "assets/logo.svg",
    "assets/bruce-proteccion-oscuro.png",
    "assets/bruce-proteccion-blanco.png",
    "assets/social-preview.png",
    "assets/arquitectura.svg",
    "assets/flujo-cliente.svg",
    "assets/ingresos.svg",
    "assets/organigrama-agentes.svg",
    "assets/roadmap-90-dias.svg",
    "docs/CHECKLIST_SEGURIDAD.md",
    "docs/EJEMPLO_INFORME.md",
    "docs/PROGRAMA_PILOTO.md",
    "docs/PROPOSITES_INNOVADORAS.md",
]


class WebParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.ids: list[str] = []
        self.anchors: list[str] = []
        self.refs: list[tuple[str, str]] = []
        self.scripts_ld: list[str] = []
        self.text_nodes: list[str] = []
        self._in_ld = False
        self._ld_buffer: list[str] = []
        self._in_skip = False
        self._skip_tag = ""
        self._text_buffer: list[str] = []
        self.tags: set[str] = set()
        self.meta: list[dict[str, str]] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        tag = tag.lower()
        self.tags.add(tag)
        data = {k.lower(): (v or "") for k, v in attrs}
        if data.get("id"):
            self.ids.append(data["id"])
        if tag == "a" and data.get("href"):
            self.anchors.append(data["href"])
        for attr in ("href", "src"):
            if data.get(attr):
                self.refs.append((tag, data[attr]))
        if tag == "meta":
            self.meta.append(data)
        if tag == "script" and data.get("type") == "application/ld+json":
            self._in_ld = True
            self._ld_buffer = []
        if tag in ("script", "style", "svg"):
            self._in_skip = True
            self._skip_tag = tag

    def handle_endtag(self, tag: str) -> None:
        tag = tag.lower()
        if tag == "script" and self._in_ld:
            self.scripts_ld.append("".join(self._ld_buffer))
            self._in_ld = False
        if self._in_skip and tag == self._skip_tag:
            self._in_skip = False
            self._skip_tag = ""

    def handle_data(self, data: str) -> None:
        if self._in_ld:
            self._ld_buffer.append(data)
        if not self._in_skip and data.strip():
            self.text_nodes.append(data.strip())


def is_local_ref(ref: str) -> bool:
    ref = ref.strip()
    if not ref or ref.startswith(("#", "mailto:", "tel:", "data:", "javascript:")):
        return False
    if ref.startswith(("http://", "https://", "//", "{{", "${")):
        return False
    return True


def validate_html(path: Path, errors: list[str]) -> WebParser:
    rel = path.relative_to(ROOT).as_posix()
    text = path.read_text(encoding="utf-8")
    parser = WebParser()
    try:
        parser.feed(text)
        parser.close()
    except Exception as exc:
        errors.append(f"{rel}: HTML inválido ({exc})")
        return parser

    seen: set[str] = set()
    for item in parser.ids:
        if item in seen:
            errors.append(f"{rel}: id duplicado -> #{item}")
        seen.add(item)

    for anchor in parser.anchors:
        if anchor.startswith("#") and len(anchor) > 1:
            target = unquote(anchor[1:].split("?", 1)[0])
            if target and target not in seen:
                errors.append(f"{rel}: ancla rota -> {anchor}")

    for tag, ref in parser.refs:
        if not is_local_ref(ref):
            continue
        clean = unquote(ref.split("#", 1)[0].split("?", 1)[0])
        if not clean:
            continue
        dest = (path.parent / clean).resolve()
        try:
            dest.relative_to(WEB)
        except ValueError:
            errors.append(f"{rel}: referencia fuera de web/ -> {ref}")
            continue
        if not dest.exists():
            errors.append(f"{rel}: recurso inexistente -> {ref} (tag {tag})")

    for index, raw in enumerate(parser.scripts_ld, start=1):
        try:
            data = json.loads(raw)
        except Exception as exc:
            errors.append(f"{rel}: JSON-LD #{index} inválido ({exc})")
            continue
        if "@context" not in data:
            errors.append(f"{rel}: JSON-LD #{index} sin @context")

    for node in parser.text_nodes:
        if "github.com" in node or node.startswith(("http://", "https://")):
            continue  # URLs e identificadores técnicos se mantienen sin espacios
        if "ITSupportIA" in node or "BruceITSupportIA" in node:
            errors.append(f"{rel}: nombre visible sin espacios -> {node[:80]}")

    return parser


def validate_landing(parser: WebParser, errors: list[str]) -> None:
    rel = LANDING.relative_to(ROOT).as_posix()
    text = LANDING.read_text(encoding="utf-8")

    for tag in ("html", "head", "body", "main", "header", "footer", "title"):
        if tag not in parser.tags:
            errors.append(f"{rel}: falta etiqueta <{tag}>")
    if 'lang="es"' not in text[:200]:
        errors.append(f'{rel}: falta lang="es"')

    required_ids = [
        "contenido", "inicio", "servicios", "metodo", "entregables",
        "autodiagnostico", "faq", "solicitar", "diagnostico-form",
        "diagResult", "diagSubmit", "resultLink",
    ]
    for item in required_ids:
        if item not in parser.ids:
            errors.append(f"{rel}: falta id crítico -> #{item}")

    metas = {m.get("name") or m.get("property") or "": m.get("content", "") for m in parser.meta}
    for key in (
        "description", "viewport", "og:title", "og:description", "og:image",
        "og:image:alt", "twitter:card", "twitter:title", "twitter:image",
    ):
        if not metas.get(key):
            errors.append(f"{rel}: falta meta -> {key}")

    for needle, label in (
        ("https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose", "CTA de issue"),
        ("solicitud-auditoria.yml", "plantilla de solicitud"),
        ("application/ld+json", "JSON-LD"),
        ("assets/site.css", "CSS del sitio"),
        ("assets/site.js", "JS del sitio"),
        ("skip-link", "skip link accesible"),
        ("Bruce IT Support IA", "nombre de marca visible"),
    ):
        if needle not in text:
            errors.append(f"{rel}: falta {label} ({needle})")

    if not parser.scripts_ld:
        errors.append(f"{rel}: sin bloque JSON-LD")
    else:
        try:
            data = json.loads(parser.scripts_ld[0])
            graph = data.get("@graph", [])
            orgs = [node for node in graph if node.get("@type") == "Organization"]
            if not orgs or orgs[0].get("name") != "Bruce IT Support IA":
                errors.append(f"{rel}: JSON-LD Organization debe llamarse 'Bruce IT Support IA'")
        except Exception:
            pass  # el error de parseo ya se reportó en validate_html

    if re.search(r"\b(pyme|pymes|smb)\b", text, flags=re.I):
        errors.append(f"{rel}: mención a segmento retirado (PYME/SMB)")
    if re.search(r"USD\s*\d|\$\s*\d", text):
        errors.append(f"{rel}: posible precio público en la landing")
    if "&lt;/summary&gt;" in text or "&lt;summary&gt;" in text:
        errors.append(f"{rel}: etiquetas summary escapadas")


def validate_onepager(parser: WebParser, errors: list[str]) -> None:
    rel = ONEPAGER.relative_to(ROOT).as_posix()
    text = ONEPAGER.read_text(encoding="utf-8")
    if "IT Support IA" not in text:
        errors.append(f"{rel}: falta el nombre de marca 'IT Support IA'")
    for needle in ("index.html", "https://github.com/flechablanca19/BruceITSupportIA"):
        if needle not in text:
            errors.append(f"{rel}: falta referencia a {needle}")
    if "application/ld+json" in text:
        if not parser.scripts_ld:
            errors.append(f"{rel}: JSON-LD declarado pero vacío")


class SmokeHandler(http.server.SimpleHTTPRequestHandler):
    """Handler equivalente al de scripts/servir-web.sh para la prueba de humo."""

    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store, max-age=0")
        super().end_headers()

    def list_directory(self, path):  # type: ignore[override]
        self.send_error(404, "Directory listing disabled")
        return None

    def send_head(self):
        path = self.translate_path(self.path)
        raw = self.path.split("?", 1)[0]
        base = os.path.basename(raw.rstrip("/"))
        if not os.path.exists(path) and "." not in base:
            self.path = "/index.html"
        return super().send_head()

    def log_message(self, format, *args) -> None:  # noqa: A002
        return


def validate_smoke(errors: list[str]) -> int:
    """Sirve web/ en un puerto efímero y verifica rutas, MIME, cuerpos y 404."""
    handler = functools.partial(SmokeHandler, directory=str(WEB))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    base = f"http://127.0.0.1:{server.server_address[1]}"
    count = 0
    try:
        checks = [
            ("/", "text/html", "Bruce IT Support IA", None),
            ("/index.html", "text/html", None, LANDING),
            ("/startup-onepager.html", "text/html", "IT Support IA", ONEPAGER),
            ("/assets/site.css", "text/css", None, WEB / "assets" / "site.css"),
            ("/assets/site.js", "javascript", None, WEB / "assets" / "site.js"),
            ("/assets/logo.svg", "image/svg+xml", None, WEB / "assets" / "logo.svg"),
            ("/assets/social-preview.png", "image/png", None, SNAPSHOT),
            ("/docs/CHECKLIST_SEGURIDAD.md", None, None, WEB / "docs" / "CHECKLIST_SEGURIDAD.md"),
            ("/ruta-inexistente", "text/html", "Bruce IT Support IA", LANDING),
        ]
        for path, ctype, needle, expected_file in checks:
            count += 1
            try:
                with urllib.request.urlopen(base + path, timeout=5) as resp:
                    status = resp.status
                    body = resp.read()
                    received_type = resp.headers.get("Content-Type", "")
            except Exception as exc:
                errors.append(f"smoke {path}: error de petición ({exc})")
                continue
            if status != 200:
                errors.append(f"smoke {path}: status {status} (esperado 200)")
            if ctype and ctype not in received_type.lower():
                errors.append(f"smoke {path}: Content-Type '{received_type}' no contiene '{ctype}'")
            if needle and needle.encode("utf-8") not in body:
                errors.append(f"smoke {path}: el cuerpo no contiene '{needle}'")
            if expected_file is not None:
                if not expected_file.exists():
                    errors.append(f"smoke {path}: falta el archivo esperado {expected_file.relative_to(ROOT)}")
                elif body != expected_file.read_bytes():
                    errors.append(f"smoke {path}: el cuerpo servido no coincide con {expected_file.relative_to(ROOT)}")

        count += 1
        try:
            urllib.request.urlopen(base + "/assets/no-existe.png", timeout=5)
            errors.append("smoke /assets/no-existe.png: debía devolver 404")
        except urllib.error.HTTPError as exc:
            if exc.code != 404:
                errors.append(f"smoke /assets/no-existe.png: status {exc.code} (esperado 404)")
        except Exception as exc:
            errors.append(f"smoke /assets/no-existe.png: error inesperado ({exc})")
    finally:
        server.shutdown()
        server.server_close()
        thread.join(timeout=2)
    return count


def validate_png() -> None:
    if not SNAPSHOT.exists():
        return
    data = SNAPSHOT.read_bytes()
    if not data.startswith(b"\x89PNG\r\n\x1a\n") or len(data) < 24:
        return  # check-repo/ET no valida PNG; aquí solo avisamos si existe
    width, height = struct.unpack(">II", data[16:24])
    if (width, height) != (1280, 640):
        print(f"check-web: aviso — social-preview.png mide {width}x{height} (esperado 1280x640)")


def validate_markdown(errors: list[str]) -> None:
    files = sorted((WEB / "docs").glob("*.md"))
    readme = WEB / "README.md"
    if readme.exists():
        files.append(readme)
    for path in files:
        rel = path.relative_to(ROOT).as_posix()
        text = path.read_text(encoding="utf-8")
        for match in re.finditer(r"!?\[[^\]]*\]\(([^)]+)\)", text):
            raw = match.group(1).strip().split()[0]
            if not raw or raw.startswith(("http://", "https://", "mailto:", "#")):
                continue
            clean = unquote(raw.split("#", 1)[0].split("?", 1)[0])
            if not clean:
                continue
            dest = (path.parent / clean).resolve()
            try:
                dest.relative_to(WEB)
            except ValueError:
                errors.append(f"{rel}: enlace fuera de web/ -> {raw}")
                continue
            if not dest.exists():
                errors.append(f"{rel}: enlace relativo roto -> {raw}")


def validate_svgs(errors: list[str]) -> None:
    for path in sorted((WEB / "assets").glob("*.svg")):
        try:
            ET.parse(path)
        except Exception as exc:
            rel = path.relative_to(ROOT).as_posix()
            errors.append(f"{rel}: SVG/XML inválido ({exc})")


def main() -> int:
    smoke = False
    for arg in sys.argv[1:]:
        if arg == "--smoke":
            smoke = True
        elif arg in ("-h", "--help"):
            print("Uso: python3 scripts/check-web.py [--smoke]")
            return 0
        else:
            print(f"check-web: opción desconocida: {arg}")
            return 2

    errors: list[str] = []
    if not LANDING.exists():
        print("check-web: falta web/index.html")
        return 1

    for rel in REQUIRED_FILES:
        if not (WEB / rel).exists():
            errors.append(f"web/{rel}: archivo obligatorio faltante")

    html_files = sorted(WEB.glob("*.html"))
    parsed: dict[Path, WebParser] = {}
    for path in html_files:
        parsed[path] = validate_html(path, errors)

    if LANDING in parsed:
        validate_landing(parsed[LANDING], errors)
    else:
        errors.append("web/index.html: no se pudo analizar")
    if ONEPAGER in parsed:
        validate_onepager(parsed[ONEPAGER], errors)

    validate_markdown(errors)
    validate_svgs(errors)
    validate_png()

    smoke_count = validate_smoke(errors) if smoke else 0

    if errors:
        print(f"check-web: {len(errors)} problema(s) encontrado(s):")
        for error in errors:
            print(f"  - {error}")
        return 1
    print(f"check-web: OK — {len(html_files)} páginas HTML y {len(REQUIRED_FILES)} archivos del paquete web revisados.")
    if smoke:
        print(f"check-web: smoke HTTP OK — {smoke_count} rutas verificadas sirviendo web/ en local.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
