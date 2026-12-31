# Política de seguridad

En Bruce IT Support IA nos tomamos la seguridad en serio: es nuestro producto. Esta política aplica a los repositorios, la documentación y los sistemas propios de Bruce IT Support IA. **No aplica a sistemas o datos de clientes**: las pruebas sobre ellos se rigen por el contrato, el NDA y la carta de autorización escrita correspondiente.

## Reportar una vulnerabilidad

Si encontrás una vulnerabilidad en nuestros repositorios o sistemas:

1. **No abras un issue público** con detalles explotables.
2. Usá **[GitHub Security Advisories](../../security/advisories/new)** (pestaña *Security → Report a vulnerability*) para un canal privado.
3. Si no podés usar advisories, contactá a [@flechablanca19](https://github.com/flechablanca19) por GitHub para coordinar un canal seguro.

Incluí, si es posible:

- Descripción del problema y su impacto.
- Pasos para reproducirlo o prueba de concepto mínima.
- Versión/commit o URL afectada.
- Tu nombre o alias y cómo contactarte.

## Qué podés esperar

| Etapa | Compromiso |
|---|---|
| Acuse de recibo | Dentro de **2 días hábiles** |
| Evaluación inicial y severidad | Dentro de **7 días hábiles** |
| Corrección o mitigación | Según severidad; coordinamos fecha de divulgación con vos |
| Crédito | En el advisory o changelog si lo deseás |

## Investigación de buena fe (safe harbor)

Consideramos investigación de buena fe la que respeta estas reglas:

- Solo pruebas sobre **nuestros propios repositorios y sistemas**, nunca sobre los de clientes o terceros.
- Sin exfiltración, modificación ni borrado de datos de terceros.
- Sin denegación de servicio, fuerza bruta ni ingeniería social.
- Sin acceder a datos que no sean tuyos más allá de lo mínimo necesario para demostrar el problema.
- Nos das un tiempo razonable para corregir antes de publicar.

Dentro de esos límites no tomaremos acciones legales ni reclamaremos por el acceso realizado. Si tenés dudas sobre el alcance, consultanos antes de probar.

## Alcance

- **Dentro de alcance**: este repositorio (documentación, scripts, configuración, infraestructura de ejemplo) y los servicios que Bruce IT Support IA publique bajo su cuenta.
- **Fuera de alcance**: repositorios de terceros referenciados en `repos/` o enlaces externos; sistemas de clientes; cuentas de GitHub de colaboradores.

Para pruebas activas (pentesting) sobre sistemas de un cliente se requiere **autorización escrita previa** con objetivos y ventana horaria definidos. Ver [SOP-03 en docs/OPERACIONES.md](docs/OPERACIONES.md#sop-03--autorización-de-pentest-y-legal).

## Buenas prácticas del repositorio

- Nunca se commitean `.env`, tokens, claves privadas ni datos de clientes.
- El CI ejecuta `scripts/check-repo.py`, `scripts/check-site.py` y `scripts/check-web.py` para detectar enlaces rotos, JSON/SVG inválidos, problemas del paquete web y posibles secretos.
- Las claves de producción se gestionan con OpenRouter y Terraform; los datos de clientes solo circulan por proveedores de producción.
