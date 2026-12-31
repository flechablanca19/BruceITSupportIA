# Despliegue multinube de la web

La web estática de **Bruce IT Support IA** (carpeta `web/`) se puede desplegar con Terraform en **AWS, Azure, Google Cloud, DigitalOcean y Huawei Cloud**, o en **local con Docker** (proveedor `kreuzwerker/docker` + contenedor Nginx), mediante stacks independientes por destino.

## Referencia completa

Toda la guía operativa está en [`infra/terraform/site/README.md`](../infra/terraform/site/README.md):

- Recursos creados en cada destino y URLs por defecto.
- Archivos `.env.example` / `.env` por proveedor y permisos mínimos.
- Comandos de despliegue, dominio personalizado, estado remoto, CI/CD y destrucción.

## Instalación guiada con preguntas

El asistente [`scripts/instalar-web.sh`](../scripts/instalar-web.sh) pregunta el proveedor y los datos necesarios, genera `.env` y `terraform.tfvars` del stack, valida con Terraform y ofrece planificar, aplicar o destruir:

```bash
./scripts/instalar-web.sh          # menú: AWS, Azure, GCP, DigitalOcean, Huawei o Docker
./scripts/instalar-web.sh docker   # o indicar el destino directo
```

## Vista previa local sin Terraform

Para revisar `web/` en local antes de desplegar no hace falta Terraform ni credenciales:

| Camino | Comando | Requisitos |
| --- | --- | --- |
| Servidor Python (recomendado) | `./scripts/servir-web.sh` | `python3` |
| Docker directo (mismo `nginx.conf` del módulo Docker) | `./scripts/servir-web.sh --motor docker` | Docker activo |
| Prueba de humo HTTP | `python3 scripts/check-web.py --smoke` | `python3` |
| Asistente, opción 7 del menú | `./scripts/instalar-web.sh --solo-local` | `python3` o Docker |

- [`scripts/servir-web.sh`](../scripts/servir-web.sh) sirve `web/` en `127.0.0.1:8080` (o el siguiente puerto libre), con `Cache-Control: no-store`, fallback a `index.html` y sin listado de directorios. Opciones: `--puerto`, `--host`, `--motor python|docker|auto`, `--abrir`, `--estricto`.
- `python3 scripts/check-web.py --smoke` levanta un servidor temporal en un puerto efímero y verifica status, `Content-Type`, contenido servido, fallback y 404; también corre en CI sin Terraform.
- El asistente [`scripts/instalar-web.sh`](../scripts/instalar-web.sh) ofrece la opción 7 (o el atajo `--solo-local`) para validar y previsualizar sin descargar Terraform ni generar `.env`.
- En Docker directo se reutiliza `infra/terraform/site/modules/docker/nginx.conf` y se monta `web/` en solo lectura; el contenedor se elimina al cortar con `Ctrl+C`.

## Comandos principales

```bash
# Validar formato y configuración de los seis stacks (sin credenciales)
./scripts/deploy-web.sh all validate

# Planificar y aplicar en una nube
./scripts/deploy-web.sh aws plan
./scripts/deploy-web.sh aws apply

# Desplegar en local con Docker (http://localhost:8080/)
./scripts/deploy-web.sh docker apply
./scripts/deploy-web.sh docker destroy

# Ver salidas (URL pública)
./scripts/deploy-web.sh aws output
```

Script: [`scripts/deploy-web.sh`](../scripts/deploy-web.sh). Cada stack tiene su propio `.env.example` en `infra/terraform/site/stacks/<destino>/`; copialo a `.env` (ignorado por git) y el script lo carga automáticamente.

## Automatización en GitHub Actions

- Validación automática en push/PR: `.github/workflows/terraform.yml`.
- Despliegue manual por nube: `.github/workflows/deploy-web.yml` (invoca `.github/workflows/_terraform-cloud.yml`).

## Archivos que se publican

Se sube el contenido de [`web/`](../web/index.html) (landing + diagnóstico interactivo). Se excluyen `README.md`, `.htaccess` y `.gitignore`. No incluyas datos confidenciales en esa carpeta: en GCP, DigitalOcean y Huawei el bucket es de lectura pública; en AWS queda privado detrás de CloudFront.
