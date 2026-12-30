#!/usr/bin/env python3
"""Valida la salud del repositorio público de BruceITSupportIA.

Chequea:
  1. JSON válido (*.json).
  2. SVG/XML bien formado (*.svg).
  3. Enlaces relativos de Markdown y HTML que apunten a archivos existentes.
  4. Ausencia de rutas absolutas locales y de posibles secretos.
  5. YAML válido en .github/ (si PyYAML está instalado).

Uso: python3 scripts/check-repo.py
"""
from __future__ import annotations

import json
import os
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parent.parent

SKIP_SEGMENTS = {
    ".git", "repos", "node_modules", ".venv", ".terraform", "dist",
    "audits", "clientes", "strix_runs", "__pycache__", "logo BRUCE",
}
SKIP_PREFIXES = (".opencode/agents", ".opencode/skills", ".opencode/logs")
SKIP_FILES = {".env", "social-preview.png", "PRECIOS.local.md"}
TEXT_EXTS = {
    ".md", ".html", ".yml", ".yaml", ".json", ".sh", ".tf", ".py",
    ".txt", ".svg", ".cjs", ".css", ".js",
}
EXTRA_TEXT_FILES = {".gitignore", ".gitattributes", ".editorconfig", ".env.example"}

SECRET_PATTERNS = [
    (r"ghp_[A-Za-z0-9]{30,}", "GitHub personal access token"),
    (r"github_pat_[A-Za-z0-9_]{20,}", "GitHub fine-grained token"),
    (r"sk-or-v1-[A-Za-z0-9]{20,}", "OpenRouter API key"),
    (r"sk-or-mgmt-[A-Za-z0-9]{20,}", "OpenRouter management key"),
    (r"AKIA[0-9A-Z]{16}", "AWS access key"),
    (r"-----BEGIN [A-Z ]+PRIVATE KEY-----", "clave privada PEM"),
]
LOCAL_PATH_PATTERNS = [
    (r"/home/[A-Za-z0-9._-]+(?:/|\b)", "ruta absoluta local (/home/...)"),
    (r"/Users/[A-Za-z0-9._-]+/", "ruta absoluta local (/Users/...)"),
]

EXTERNAL_PREFIXES = (
    "http://", "https://", "mailto:", "tel:", "data:", "javascript:", "#",
)
GITHUB_DYNAMIC_PREFIXES = (
    "../../issues", "../../discussions", "../../security", "../../pulls",
    "../../releases", "../../actions", "../../graphs",
)


def is_skipped(path: Path) -> bool:
    rel = path.relative_to(ROOT).as_posix()
    parts = path.relative_to(ROOT).parts
    if any(part in SKIP_SEGMENTS for part in parts):
        return True
    if any(rel == p or rel.startswith(p + "/") for p in SKIP_PREFIXES):
        return True
    if rel in SKIP_FILES or path.name == ".env":
        return True
    return False


def iter_files() -> list[Path]:
    files: list[Path] = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dp = Path(dirpath)
        dirnames[:] = [
            d for d in dirnames
            if d not in SKIP_SEGMENTS
            and not is_skipped(dp / d / ".__probe__")
        ]
        for name in filenames:
            p = dp / name
            if not is_skipped(p):
                files.append(p)
    return sorted(files)


def is_text(path: Path) -> bool:
    return path.suffix.lower() in TEXT_EXTS or path.name in EXTRA_TEXT_FILES or path.name.startswith(".env")


def strip_code(text: str) -> str:
    text = re.sub(r"```.*?```", "", text, flags=re.S)
    text = re.sub(r"~~~.*?~~~", "", text, flags=re.S)
    text = re.sub(r"`[^`\n]*`", "", text)
    return text


def check_target(src: Path, target: str, errors: list[str]) -> None:
    raw = target.strip().strip("<>").split()[0] if target.strip() else ""
    if not raw or raw.startswith(EXTERNAL_PREFIXES):
        return
    if raw.startswith(GITHUB_DYNAMIC_PREFIXES) or "{{" in raw or "${" in raw:
        return
    clean = unquote(raw.split("#", 1)[0].split("?", 1)[0])
    if not clean:
        return
    dest = (src.parent / clean).resolve()
    try:
        dest.relative_to(ROOT)
    except ValueError:
        return
    if not dest.exists():
        errors.append(f"{src.relative_to(ROOT)}: enlace roto -> {raw}")


def main() -> int:
    errors: list[str] = []
    checked = 0
    yaml_available = True
    try:
        import yaml  # type: ignore
    except Exception:
        yaml, yaml_available = None, False

    for path in iter_files():
        rel = path.relative_to(ROOT).as_posix()
        checked += 1

        if path.suffix == ".json":
            try:
                json.loads(path.read_text(encoding="utf-8"))
            except Exception as exc:
                errors.append(f"{rel}: JSON inválido ({exc})")

        if path.suffix == ".svg":
            try:
                ET.parse(path)
            except Exception as exc:
                errors.append(f"{rel}: SVG/XML inválido ({exc})")

        if yaml is not None and path.suffix in {".yml", ".yaml"}:
            try:
                yaml.safe_load(path.read_text(encoding="utf-8"))
            except Exception as exc:
                errors.append(f"{rel}: YAML inválido ({exc})")

        if not is_text(path) or path.suffix in {".svg", ".png"}:
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue

        for pattern, label in SECRET_PATTERNS:
            if re.search(pattern, text):
                errors.append(f"{rel}: posible secreto detectado ({label})")
        for pattern, label in LOCAL_PATH_PATTERNS:
            if re.search(pattern, text):
                errors.append(f"{rel}: {label}")

        if path.suffix == ".md":
            clean = strip_code(text)
            for m in re.finditer(r"!?\[[^\]]*\]\(([^)]+)\)", clean):
                check_target(path, m.group(1), errors)
            for m in re.finditer(r'<img\b[^>]*\bsrc="([^"]+)"', clean):
                check_target(path, m.group(1), errors)
        elif path.suffix == ".html":
            clean = strip_code(text)
            for m in re.finditer(r'\b(?:src|href)="([^"]+)"', clean):
                check_target(path, m.group(1), errors)

    if yaml_available:
        extra = "JSON, SVG, enlaces, secretos y YAML"
    else:
        extra = "JSON, SVG, enlaces y secretos (YAML omitido: instalar PyYAML)"
    if errors:
        print(f"check-repo: {len(errors)} problema(s) encontrado(s):")
        for e in errors:
            print(f"  - {e}")
        return 1
    print(f"check-repo: OK — {checked} archivos revisados ({extra}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
