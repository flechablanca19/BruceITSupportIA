#!/usr/bin/env python3
"""Valida la landing comercial y los recursos HTML publicados en docs/.

Chequea:
  1. HTML bien formado y sin IDs duplicados.
  2. Anclas internas (#id) con destino existente.
  3. Recursos locales referenciados (CSS, JS, imágenes) existentes.
  4. JSON-LD válido en la landing.
  5. Elementos críticos de conversión, SEO y accesibilidad.
  6. Sitemap/robots coherentes con la URL pública de GitHub Pages.

Uso: python3 scripts/check-site.py
"""
from __future__ import annotations

import json
import re
import sys
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlparse

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
SITE_URL = "https://flechablanca19.github.io/BruceITSupportIA/"
LANDING = DOCS / "index.html"


class SiteParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.ids: list[str] = []
        self.anchors: list[str] = []
        self.refs: list[tuple[str, str]] = []
        self.scripts_ld: list[str] = []
        self._in_ld = False
        self._ld_buffer: list[str] = []
        self.tags: set[str] = set()
        self.meta: list[dict[str, str]] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        self.tags.add(tag.lower())
        data = {k.lower(): (v or "") for k, v in attrs}
        if "id" in data and data["id"]:
            self.ids.append(data["id"])
        if tag.lower() == "a" and data.get("href"):
            self.anchors.append(data["href"])
        for attr in ("href", "src"):
            if data.get(attr):
                self.refs.append((tag.lower(), data[attr]))
        if tag.lower() == "meta":
            self.meta.append(data)
        if tag.lower() == "script" and data.get("type") == "application/ld+json":
            self._in_ld = True
            self._ld_buffer = []

    def handle_endtag(self, tag: str) -> None:
        if tag.lower() == "script" and self._in_ld:
            self.scripts_ld.append("".join(self._ld_buffer))
            self._in_ld = False

    def handle_data(self, data: str) -> None:
        if self._in_ld:
            self._ld_buffer.append(data)


def is_local_ref(ref: str) -> bool:
    ref = ref.strip()
    if not ref or ref.startswith(("#", "mailto:", "tel:", "data:", "javascript:")):
        return False
    if ref.startswith(("http://", "https://", "//", "{{", "${")):
        return False
    return True


def validate_html(path: Path, errors: list[str]) -> SiteParser:
    rel = path.relative_to(ROOT).as_posix()
    text = path.read_text(encoding="utf-8")
    parser = SiteParser()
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
            dest.relative_to(ROOT)
        except ValueError:
            errors.append(f"{rel}: referencia fuera del repo -> {ref}")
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

    return parser


def validate_landing(parser: SiteParser, errors: list[str]) -> None:
    rel = LANDING.relative_to(ROOT).as_posix()
    text = LANDING.read_text(encoding="utf-8")

    required_tags = ["html", "head", "body", "main", "header", "footer", "title"]
    for tag in required_tags:
        if tag not in parser.tags:
            errors.append(f"{rel}: falta etiqueta <{tag}>")
    if "es" not in text[:200]:
        errors.append(f"{rel}: falta lang=\"es\"")

    required_ids = [
        "contenido", "inicio", "servicios", "metodo", "entregables",
        "autodiagnostico", "faq", "solicitar", "diagnostico-form",
        "diagResult", "diagSubmit", "resultLink",
    ]
    for item in required_ids:
        if item not in parser.ids:
            errors.append(f"{rel}: falta id crítico -> #{item}")

    metas = {m.get("name") or m.get("property") or "": m.get("content", "") for m in parser.meta}
    for key in ("description", "viewport", "og:title", "og:description", "og:image", "twitter:card"):
        if not metas.get(key):
            errors.append(f"{rel}: falta meta -> {key}")

    for needle, label in [
        ("https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose", "CTA de issue"),
        ("solicitud-auditoria.yml", "plantilla de solicitud"),
        ("application/ld+json", "JSON-LD"),
        ("assets/site.css", "CSS del sitio"),
        ("assets/site.js", "JS del sitio"),
        ("skip-link", "skip link accesible"),
    ]:
        if needle not in text:
            errors.append(f"{rel}: falta {label} ({needle})")

    if re.search(r"\b(pyme|pymes|smb)\b", text, flags=re.I):
        errors.append(f"{rel}: mención a segmento retirado (PYME/SMB)")
    if re.search(r"USD\s*\d|\$\s*\d", text):
        errors.append(f"{rel}: posible precio público en la landing")
    if "&lt;/summary&gt;" in text or "&lt;summary&gt;" in text:
        errors.append(f"{rel}: etiquetas summary escapadas")


def validate_site_files(errors: list[str]) -> None:
    robots = DOCS / "robots.txt"
    sitemap = DOCS / "sitemap.xml"
    nojekyll = DOCS / ".nojekyll"
    for path in (robots, sitemap, nojekyll):
        if not path.exists():
            errors.append(f"{path.relative_to(ROOT)}: falta archivo de publicación")
    if robots.exists() and SITE_URL + "sitemap.xml" not in robots.read_text(encoding="utf-8"):
        errors.append("docs/robots.txt: no referencia el sitemap público")
    if sitemap.exists():
        try:
            tree = ET.parse(sitemap)
        except Exception as exc:
            errors.append(f"docs/sitemap.xml: XML inválido ({exc})")
        else:
            ns = {"sm": "http://www.sitemaps.org/schemas/sitemap/0.9"}
            locs = [el.text or "" for el in tree.findall(".//sm:loc", ns)]
            if SITE_URL not in locs:
                errors.append("docs/sitemap.xml: falta la URL de la landing")
    canonical = re.search(r'<link rel="canonical" href="([^"]+)"', LANDING.read_text(encoding="utf-8"))
    if not canonical or canonical.group(1) != SITE_URL:
        errors.append(f"docs/index.html: canonical debe ser {SITE_URL}")


def validate_js_syntax(errors: list[str]) -> None:
    js = DOCS / "assets" / "site.js"
    if not js.exists():
        errors.append("docs/assets/site.js: no existe")
        return
    text = js.read_text(encoding="utf-8")
    if "use strict" not in text:
        errors.append("docs/assets/site.js: falta 'use strict'")
    if "ISSUE_BASE" not in text or "solicitud-auditoria.yml" not in text:
        errors.append("docs/assets/site.js: falta integración con el formulario de issue")


def main() -> int:
    errors: list[str] = []
    if not LANDING.exists():
        print("check-site: falta docs/index.html")
        return 1

    total = 0
    for path in sorted(DOCS.glob("*.html")):
        parser = validate_html(path, errors)
        total += 1
        if path == LANDING:
            validate_landing(parser, errors)
    validate_site_files(errors)
    validate_js_syntax(errors)

    if errors:
        print(f"check-site: {len(errors)} problema(s) encontrado(s):")
        for error in errors:
            print(f"  - {error}")
        return 1
    print(f"check-site: OK — {total} páginas HTML, JSON-LD, anclas, recursos y publicación revisados.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
