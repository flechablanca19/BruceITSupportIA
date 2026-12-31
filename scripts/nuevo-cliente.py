#!/usr/bin/env python3
"""Genera un packet local de propuesta y onboarding para un cliente.

Crea una carpeta bajo `propuestas/` (ignorada por git) con:
  - propuesta.md
  - autorizacion-pruebas.md
  - kickoff.md
  - README.md

No envía nada a Internet, no usa dependencias externas y no incluye
importes: los precios se completan localmente a partir de PRECIOS.local.md
con revisión humana (HITL).

Uso:
  python3 scripts/nuevo-cliente.py --cliente "Estudio XYZ" --servicio "Auditoría Express" \
      --contacto "Ana Pérez" --stack "Next.js + PostgreSQL en AWS" \
      --dolor "Un cliente enterprise pide garantías de seguridad"
"""
from __future__ import annotations

import argparse
import datetime as dt
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SERVICIOS = {
    "Auditoría Express": {
        "resumen": "Revisión acotada de una aplicación o API para obtener una foto clara del riesgo y un plan de quick wins.",
        "entregables": [
            "Informe ejecutivo con top de riesgos y prioridades de negocio.",
            "Informe técnico con evidencia, severidad y fix mínimo propuesto.",
            "Plan de remediación priorizado y sesión de devolución.",
        ],
        "plazo": "1–2 semanas",
        "fuera": [
            "Pentesting dinámico sobre producción.",
            "Implementación de fixes o cambios de código.",
            "Más de una aplicación o API en el alcance inicial.",
        ],
        "metodo": "Revisión estática, análisis de dependencias/CVEs y validación de hallazgos con verificación independiente y revisión HITL.",
    },
    "Auditoría Completa": {
        "resumen": "Auditoría profunda para aplicaciones con datos sensibles, pagos o exigencias de clientes enterprise.",
        "entregables": [
            "Informe ejecutivo y técnico con hallazgos verificados.",
            "Pentest autorizado en staging y enriquecimiento CVE (CVSS/EPSS/KEV).",
            "Plan de remediación, sesión de cierre y re-test acotado.",
        ],
        "plazo": "3–4 semanas",
        "fuera": [
            "Pruebas activas sobre producción sin ventana aprobada.",
            "Sistemas de terceros o proveedores no autorizados.",
            "Implementación de fixes fuera del re-test acotado.",
        ],
        "metodo": "Auditoría source-first en 6 fases, pentest autorizado en staging, validación adversarial y verificación independiente.",
    },
    "Ciber-Soporte mensual": {
        "resumen": "Acompañamiento recurrente de seguridad y soporte IT para sostener la higiene operativa todos los meses.",
        "entregables": [
            "Monitorización de CVEs relevantes para el stack con priorización EPSS/KEV.",
            "Soporte N1/N2 según plan, runbook e informe mensual.",
            "Revisión periódica de accesos, riesgos y próximos pasos.",
        ],
        "plazo": "Mensual (onboarding inicial de 1–2 semanas)",
        "fuera": [
            "Auditoría completa anual salvo que esté incluida en el plan.",
            "Cambios críticos en producción sin aprobación del cliente.",
            "Soporte de dispositivos o sistemas no incluidos en el inventario.",
        ],
        "metodo": "Monitorización continua con agentes IA, triage por exposición/severidad, y aprobación humana para cambios críticos y gastos.",
    },
    "Evaluación de Agentes IA": {
        "resumen": "QA de calidad, seguridad, solapamiento e impacto de agentes y skills antes de automatizar procesos críticos.",
        "entregables": [
            "Score de calidad y seguridad por agente/skill evaluado.",
            "Hallazgos priorizados con recomendaciones concretas.",
            "Plan de mejora y criterios de aprobación para producción.",
        ],
        "plazo": "1–2 semanas",
        "fuera": [
            "Rediseño completo de la plataforma de agentes.",
            "Acceso a datos productivos sin acuerdo de confidencialidad.",
            "Certificación de cumplimiento regulatorio.",
        ],
        "metodo": "Evaluación con SkillEvaluator, revisión de permisos, prompts y herramientas, y validación humana de conclusiones.",
    },
    "Taller IA segura": {
        "resumen": "Sesión práctica para dirección y equipos sobre uso de IA con criterio de seguridad y prevención de riesgos.",
        "entregables": [
            "Sesión de 1 día (o módulos acordados) con demo práctica.",
            "Material de apoyo y checklist de adopción segura.",
            "Resumen de riesgos y recomendaciones iniciales.",
        ],
        "plazo": "1 día",
        "fuera": [
            "Auditoría técnica de sistemas en producción.",
            "Desarrollo de integraciones a medida.",
            "Asesoramiento legal o regulatorio.",
        ],
        "metodo": "Contenido preparado por agentes, dictado y validado por un responsable humano, con casos y ejercicios adaptados al equipo.",
    },
}

ISSUE_URL = "https://github.com/flechablanca19/BruceITSupportIA/issues/new/choose"


def slugify(text: str) -> str:
    normalized = unicodedata.normalize("NFKD", text)
    ascii_text = normalized.encode("ascii", "ignore").decode("ascii")
    slug = re.sub(r"[^a-zA-Z0-9]+", "-", ascii_text).strip("-").lower()
    return slug or "cliente"


def propuesta_md(datos: dict[str, str], servicio: dict[str, object], fecha: str) -> str:
    entregables = "\n".join(f"- {item}" for item in servicio["entregables"])  # type: ignore[index]
    fuera = "\n".join(f"- {item}" for item in servicio["fuera"])  # type: ignore[index]
    return f"""# Propuesta — {datos['servicio']} para {datos['cliente']}

**Fecha:** {fecha}  
**Contacto:** {datos['contacto']}  
**Validez de la oferta:** 15 días  
**Estado:** borrador local — requiere revisión HITL antes de enviar

## 1. Contexto y dolor detectado

{datos['dolor']}

**Stack / activos declarados:** {datos['stack']}

## 2. Servicio propuesto

**{datos['servicio']}** — {servicio['resumen']}

**Plazo estimado:** {servicio['plazo']}

## 3. Alcance incluido

{entregables}

## 4. Fuera de alcance

{fuera}

## 5. Metodología y herramientas

{servicio['metodo']}

Toda prueba activa requiere autorización escrita previa con objetivos, ventana horaria y límites. Los datos de clientes se procesan solo en entornos de producción con guardrails; nunca en herramientas de desarrollo.

## 6. Cronograma e hitos

| Hito | Contenido | Responsable |
|---|---|---|
| D+0 | Propuesta aceptada, NDA y autorización si aplica | Cliente + BruceITSupportIA |
| D+1 a D+3 | Kickoff, accesos de solo lectura y relevamiento | Equipo |
| D+4 a cierre | Ejecución, validación adversarial y QA | BruceITSupportIA |
| Cierre | Entrega de informes y sesión de devolución | BruceITSupportIA + Cliente |

> Ajustar fechas según urgencia declarada: **{datos['urgencia']}**.

## 7. Precio y forma de pago

**Precio:** a solicitud. Completar este apartado localmente usando `PRECIOS.local.md` y la aprobación del fundador (HITL). No publicar importes en GitHub.

**Forma de pago:** a acordar en el SOW (transferencia o medio equivalente).

## 8. Supuestos y dependencias

- El cliente designa un responsable para aprobar accesos, cambios y entregables.
- La documentación y accesos de solo lectura se entregan dentro de los primeros 3 días hábiles.
- Las pruebas activas se realizan en staging salvo ventana aprobada por escrito.
- Cambios de alcance se cotizan y aprueban por separado.

## 9. Próximo paso

Si la propuesta es aceptada, coordinamos NDA/autorización, kickoff y fecha de inicio. Para consultas públicas sin información confidencial: {ISSUE_URL}
"""


def autorizacion_md(datos: dict[str, str], fecha: str) -> str:
    return f"""# Autorización de pruebas de seguridad (borrador)

**Cliente:** {datos['cliente']}  
**Contacto:** {datos['contacto']}  
**Fecha de preparación:** {fecha}  
**Estado:** plantilla — completar, revisar con abogado y firmar antes de cualquier prueba activa

> Este documento es una plantilla operativa. No reemplaza la revisión legal correspondiente. Sin firma no se ejecuta ninguna prueba activa.

## 1. Partes

El/la abajo firmante, en representación de **{datos['cliente']}** (el “Cliente”), autoriza a **BruceITSupportIA** a realizar pruebas de seguridad sobre los objetivos y dentro de la ventana indicados.

## 2. Objetivos autorizados

- Objetivo 1: ________________________________________________
- Objetivo 2: ________________________________________________
- Repositorios / entornos incluidos: __________________________

## 3. Ventana y límites

- Desde: __________________ hasta: __________________ (zona horaria: __________)
- Entorno preferido: staging / preproducción.
- Límites y exclusiones: _____________________________________
- Sin denegación de servicio, fuerzas bruta, ingeniería social ni acceso a datos reales de terceros salvo autorización expresa.
- Contacto de emergencia del Cliente: ________________________
- Contacto de emergencia del proveedor: ______________________

## 4. Compromisos de BruceITSupportIA

1. Usar la información solo para el alcance autorizado.
2. No causar daño deliberado ni interrumpir servicios.
3. Informar de inmediato hallazgos críticos y coordinar mitigaciones.
4. Custodiar la información con confidencialidad y devolver o borrar accesos al finalizar según el acuerdo.
5. No divulgar vulnerabilidades sin acuerdo previo y plazo coordinado.

## 5. Firmas

**Por el Cliente**

Nombre y cargo: ______________________________  
Firma: _______________________________________  
Fecha: _______________________________________

**Por BruceITSupportIA**

Nombre y cargo: ______________________________  
Firma: _______________________________________  
Fecha: _______________________________________
"""


def kickoff_md(datos: dict[str, str], servicio: dict[str, object], fecha: str) -> str:
    entregables = "\n".join(f"- [ ] {item}" for item in servicio["entregables"])  # type: ignore[index]
    return f"""# Kickoff y checklist operativo — {datos['cliente']}

**Servicio:** {datos['servicio']}  
**Fecha de generación:** {fecha}  
**Responsable HITL:** fundador de BruceITSupportIA  
**Carpeta local:** `propuestas/` (no versionar)

## Antes de ejecutar

- [ ] Propuesta revisada y aprobada por el fundador (HITL).
- [ ] NDA firmado si el cliente lo requiere.
- [ ] Autorización de pruebas firmada si habrá pentest, escaneo o acción activa.
- [ ] Alcance, exclusiones y contactos confirmados por escrito.
- [ ] Workspace del cliente separado; sin datos confidenciales en herramientas de desarrollo.
- [ ] Inventario inicial de activos y accesos de solo lectura.
- [ ] Canal de comunicación y ventana horaria acordados.

## Datos del cliente

- **Cliente:** {datos['cliente']}
- **Contacto:** {datos['contacto']}
- **Stack / activos:** {datos['stack']}
- **Dolor principal:** {datos['dolor']}
- **Urgencia:** {datos['urgencia']}

## Entregables comprometidos

{entregables}

- [ ] Informe revisado por el fundador antes de enviar.
- [ ] Sesión de cierre agendada/realizada.
- [ ] Métricas registradas: duración, coste LLM, horas humanas, incidencias y feedback.

## Seguimiento

- [ ] Re-test de fixes críticos/altos si está en alcance.
- [ ] Propuesta de siguiente paso (cierre interno, re-test o Ciber-Soporte).
- [ ] Encuesta breve de salida y permiso para caso anonimizado (opcional).
- [ ] Revocación de accesos y borrado según retención acordada.

## Recordatorios de seguridad

- Los issues de GitHub son públicos: no pegar credenciales ni datos de clientes.
- No ejecutar acciones destructivas ni cambios en producción sin aprobación expresa.
- Ante un incidente, activar SOP-08 y comunicar por el canal privado acordado.
"""


def readme_md(datos: dict[str, str], fecha: str) -> str:
    return f"""# Packet local — {datos['cliente']}

Generado el {fecha} por `scripts/nuevo-cliente.py`.

## Archivos

- `propuesta.md` — borrador de propuesta comercial (precio a completar localmente).
- `autorizacion-pruebas.md` — plantilla de autorización para pruebas activas.
- `kickoff.md` — checklist de onboarding, ejecución y cierre.

## Reglas

- Esta carpeta vive en `propuestas/`, ignorada por git. **No subirla al repositorio público.**
- No incluir secretos, credenciales ni datos personales de terceros en archivos versionados.
- Cualquier cambio de precio, alcance o aspecto legal requiere revisión HITL.
- Completar el precio localmente a partir de `PRECIOS.local.md`; no publicarlo en GitHub.

## Siguiente paso

1. Revisar y personalizar `propuesta.md`.
2. Validar alcance, NDA y autorización.
3. Enviar por el canal acordado y registrar el seguimiento.
"""


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Genera un packet local de propuesta y onboarding en propuestas/."
    )
    parser.add_argument("--cliente", required=True, help="Nombre o alias del cliente.")
    parser.add_argument(
        "--servicio",
        choices=list(SERVICIOS),
        default="Auditoría Express",
        help="Servicio a proponer (por defecto: Auditoría Express).",
    )
    parser.add_argument("--contacto", default="[completar contacto]", help="Persona de contacto.")
    parser.add_argument("--stack", default="[completar stack y activos]", help="Stack y activos relevantes.")
    parser.add_argument("--dolor", default="[completar dolor o problema principal]", help="Problema principal.")
    parser.add_argument(
        "--urgencia",
        default="Exploratoria (sin fecha definida)",
        help="Urgencia declarada por el cliente.",
    )
    parser.add_argument(
        "--output-dir",
        default=None,
        help="Carpeta base de salida (por defecto: propuestas/ dentro del repo).",
    )
    parser.add_argument(
        "--forzar",
        action="store_true",
        help="Sobrescribe los archivos si la carpeta del cliente ya existe.",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    cliente = args.cliente.strip()
    if not cliente:
        print("Error: --cliente no puede estar vacío.", file=sys.stderr)
        return 2

    fecha = dt.date.today().isoformat()
    datos = {
        "cliente": cliente,
        "servicio": args.servicio,
        "contacto": args.contacto.strip(),
        "stack": args.stack.strip(),
        "dolor": args.dolor.strip(),
        "urgencia": args.urgencia.strip(),
    }

    base = Path(args.output_dir).expanduser().resolve() if args.output_dir else ROOT / "propuestas"
    destino = base / f"{fecha}-{slugify(cliente)}"
    if destino.exists() and not args.forzar:
        print(
            f"Error: ya existe {destino}. Usá otro --cliente o agregá --forzar para sobrescribir.",
            file=sys.stderr,
        )
        return 2
    destino.mkdir(parents=True, exist_ok=True)

    servicio = SERVICIOS[args.servicio]
    archivos = {
        "propuesta.md": propuesta_md(datos, servicio, fecha),
        "autorizacion-pruebas.md": autorizacion_md(datos, fecha),
        "kickoff.md": kickoff_md(datos, servicio, fecha),
        "README.md": readme_md(datos, fecha),
    }
    for nombre, contenido in archivos.items():
        (destino / nombre).write_text(contenido, encoding="utf-8")

    print(f"Packet generado en: {destino}")
    for nombre in archivos:
        print(f"  - {nombre}")
    print("Recordatorio: completar precios localmente y revisar HITL antes de enviar.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
