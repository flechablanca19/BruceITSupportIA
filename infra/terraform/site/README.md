# Infraestructura Terraform multinube · Bruce IT Support IA

Infraestructura como código para publicar la web estática de **Bruce IT Support IA** (la carpeta [`web/`](../../../web/index.html)) en **AWS, Azure, Google Cloud, DigitalOcean y Huawei Cloud**, o en **local con Docker**.

Cada nube (y Docker) es un **stack independiente** con su propio estado de Terraform y comparte los módulos reutilizables de `modules/`. Así podés desplegar en un solo destino sin necesitar credenciales de los demás.

## Qué crea cada destino

| Destino | Recursos | URL por defecto | Dominio personalizado |
|---|---|---|---|
| **AWS** | Bucket S3 privado + CloudFront con Origin Access Control + cifrado SSE + ACM/Route 53 opcional | `https://<distribución>.cloudfront.net/` | Sí, con `domain_name` + `aws_route53_zone_id` (emite certificado ACM y crea alias) o `aws_certificate_arn` |
| **Azure** | Resource Group + Storage Account (`StorageV2`) + Static Website (`$web`) + CDN opcional | `https://<cuenta>.z13.web.core.windows.net/` | Vía CDN (`enable_cdn = true`); el dominio propio se valida en Azure CDN |
| **Google Cloud** | Bucket de Cloud Storage con website hosting + lectura pública + HTTPS Load Balancer/Cloud CDN opcional | `https://storage.googleapis.com/<bucket>/index.html` | Sí, con `domain_name`: crea certificado gestionado y balanceador HTTPS; apuntá el DNS a `load_balancer_ip` |
| **DigitalOcean** | Space público (`public-read`) + CDN opcional | `https://<bucket>.<región>.digitaloceanspaces.com/index.html` | Sí, con `enable_cdn = true`, `domain_name` y `do_cdn_certificate_name` |
| **Huawei Cloud** | Bucket OBS público + website hosting (`index.html` / `error.html`) + carga de objetos | `https://<bucket>.obs.<región>.myhuaweicloud.com/index.html` | CNAME al bucket o CDN propio de Huawei |
| **Docker (local)** | Contenedor Nginx con `web/` montado en solo lectura (`nginx.conf` con fallback a `index.html`) | `http://localhost:8080/` | No aplica (para dominio/HTTPS en local, usar un proxy reverso propio) |

Los módulos de nube suben los archivos de `web/` automáticamente (excluyen `README.md`, `.htaccess` y `.gitignore`) y detectan cambios por `etag`/`md5` al volver a aplicar. El módulo Docker sirve `web/` montado directamente, por lo que los cambios se ven al recargar el navegador.

## Estructura

```text
infra/terraform/site/
├── modules/
│   ├── aws/            # S3 + CloudFront + ACM/Route 53
│   ├── azure/          # Storage static website + CDN
│   ├── gcp/            # Cloud Storage + HTTPS LB/CDN
│   ├── digitalocean/   # Spaces + CDN
│   ├── huawei/         # OBS + website hosting
│   └── docker/         # Nginx local (contenedor Docker)
├── stacks/
│   ├── aws/            # Root Terraform independiente (estado propio)
│   ├── azure/
│   ├── gcp/
│   ├── digitalocean/
│   ├── huawei/
│   └── docker/
└── README.md
```

Cada stack contiene `versions.tf`, `providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `terraform.tfvars.example` y `.env.example`.

## Requisitos

- **Terraform >= 1.5** (validado con 1.17.3).
- Credenciales de **solo el destino que vas a desplegar** (archivo `.env` del stack, variables de entorno o identidad de CI).
- Para Docker local: Docker Engine y el daemon en ejecución (proveedor `kreuzwerker/docker`).
- Opcional: dominio propio y acceso a su DNS (solo nubes).

## Instalación guiada (asistente interactivo)

La forma más rápida de configurar y desplegar es el asistente [`scripts/instalar-web.sh`](../../../scripts/instalar-web.sh). Hace preguntas simples según el proveedor, genera `.env` y `terraform.tfvars`, valida con Terraform y permite planificar, aplicar o destruir:

```bash
./scripts/instalar-web.sh              # menú de proveedores
./scripts/instalar-web.sh aws          # o indicar el destino directamente
./scripts/instalar-web.sh docker
```

Qué hace:

1. Verifica Terraform y, si falta, lo instala en `~/.local/bin`.
2. Pregunta el destino (AWS, Azure, GCP, DigitalOcean, Huawei Cloud o Docker local) y los datos necesarios con valores sugeridos (bucket único, región, dominio opcional, puerto libre en Docker, etc.).
3. Escribe `stacks/<destino>/.env` con permisos `600` y `stacks/<destino>/terraform.tfvars` (ambos ignorados por git) y los formatea.
4. Ejecuta `terraform validate` a través de `deploy-web.sh`.
5. Ofrece: solo validar, planificar, **planificar y aplicar** (por defecto) o destruir.

En Docker detecta si el puerto 8080 está ocupado y sugiere el siguiente libre; para las nubes las credenciales se piden de forma oculta y se guardan solo en el `.env` del stack.

## Inicio rápido manual (ejemplo AWS)

```bash
# 1. Entorno del proveedor (ignorado por git)
cp infra/terraform/site/stacks/aws/.env.example \
   infra/terraform/site/stacks/aws/.env
# Editá .env con tus credenciales de AWS.

# 2. Variables del stack (ignorado por git)
cp infra/terraform/site/stacks/aws/terraform.tfvars.example \
   infra/terraform/site/stacks/aws/terraform.tfvars
# Editá terraform.tfvars: el nombre del bucket debe ser globalmente único.

./scripts/deploy-web.sh aws plan
./scripts/deploy-web.sh aws apply
./scripts/deploy-web.sh aws output
```

Inicio rápido en local con Docker:

```bash
./scripts/deploy-web.sh docker apply   # publica web/ en http://localhost:8080/
./scripts/deploy-web.sh docker output
./scripts/deploy-web.sh docker destroy
```

El script [`scripts/deploy-web.sh`](../../../scripts/deploy-web.sh) acepta:

```bash
./scripts/deploy-web.sh <aws|azure|gcp|digitalocean|huawei|docker|all> \
  [validate|plan|apply|destroy|output]
```

El script carga automáticamente `infra/terraform/site/stacks/<destino>/.env` si existe y no pisa variables ya definidas en la shell (los secretos/export de CI tienen prioridad).

También podés ejecutar Terraform directamente desde cada stack:

```bash
cd infra/terraform/site/stacks/aws
terraform init
terraform plan
terraform apply
terraform output website_url
```

> **Nombres únicos:** los buckets de AWS S3, GCP, DigitalOcean Spaces y Huawei OBS son globalmente únicos. Cambiá los valores por defecto de `terraform.tfvars.example` antes de aplicar.

## Archivos .env por proveedor

Cada stack tiene su propio `.env.example` (versionado) y su `.env` local (ignorado por git):

| Destino | Plantilla / archivo local | Variables principales |
|---|---|---|
| **AWS** | `stacks/aws/.env.example` → `stacks/aws/.env` | `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION` |
| **Azure** | `stacks/azure/.env.example` → `stacks/azure/.env` | `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID` |
| **Google Cloud** | `stacks/gcp/.env.example` → `stacks/gcp/.env` | `GOOGLE_APPLICATION_CREDENTIALS` (ruta absoluta), `TF_VAR_gcp_project_id` |
| **DigitalOcean** | `stacks/digitalocean/.env.example` → `stacks/digitalocean/.env` | `DIGITALOCEAN_TOKEN`, `SPACES_ACCESS_KEY_ID`, `SPACES_SECRET_ACCESS_KEY` |
| **Huawei Cloud** | `stacks/huawei/.env.example` → `stacks/huawei/.env` | `HUAWEICLOUD_ACCESS_KEY`, `HUAWEICLOUD_SECRET_KEY`, `HUAWEICLOUD_PROJECT_NAME`, `HUAWEICLOUD_REGION` |
| **Docker (local)** | `stacks/docker/.env.example` → `stacks/docker/.env` | Opcionales: `DOCKER_HOST`, `DOCKER_CONTEXT`, `DOCKER_TLS_VERIFY`, `DOCKER_CERT_PATH` |

- Crear el `.env` local: `cp infra/terraform/site/stacks/<destino>/.env.example infra/terraform/site/stacks/<destino>/.env` y completar los valores.
- `scripts/deploy-web.sh` lee `stacks/<destino>/.env` automáticamente; las variables ya exportadas en la shell tienen prioridad.
- Si ejecutás Terraform directamente dentro del stack, cargá el archivo con `set -a; source .env; set +a` antes de `terraform plan/apply`.
- Los `.env` están en `.gitignore`: **no se versionan secretos**. Los `.env.example` solo tienen placeholders.

## Credenciales por destino

| Destino | Variables de entorno |
|---|---|
| **AWS** | `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` (opcional `AWS_SESSION_TOKEN`), `AWS_REGION` |
| **Azure** | `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID` (o Azure CLI / Managed Identity / OIDC) |
| **Google Cloud** | `GOOGLE_APPLICATION_CREDENTIALS` (ruta al JSON del service account) o `gcloud auth application-default login`; el proyecto va en `gcp_project_id` |
| **DigitalOcean** | `DIGITALOCEAN_TOKEN`, `SPACES_ACCESS_KEY_ID`, `SPACES_SECRET_ACCESS_KEY` |
| **Huawei Cloud** | `HUAWEICLOUD_ACCESS_KEY`, `HUAWEICLOUD_SECRET_KEY`, `HUAWEICLOUD_PROJECT_NAME` (o `HUAWEICLOUD_PROJECT_ID`), `HUAWEICLOUD_REGION` |
| **Docker (local)** | Sin credenciales; conexión al daemon local (`DOCKER_HOST` opcional) |

Permisos mínimos orientativos:

- **AWS:** S3 (crear/gestionar bucket y objetos), CloudFront (distribuciones y OAC), IAM policy document y, si usás Route 53/ACM, permisos de ACM y Route 53 en `us-east-1`/la zona.
- **Azure:** contribuidor en el resource group (Storage Account, blobs y CDN si se activa).
- **GCP:** `roles/storage.admin` en el proyecto y `roles/compute.admin` si usás dominio con Load Balancer (para demo, `roles/editor`).
- **DigitalOcean:** token con acceso a Spaces y, si usás CDN, certificados/edge.
- **Huawei:** acceso a OBS (crear buckets y objetos).
- **Docker:** usuario con acceso al socket del daemon (`/var/run/docker.sock`) y salida para descargar la imagen `nginx:1.27-alpine`.

## Despliegue por nube

### AWS

```bash
export AWS_ACCESS_KEY_ID="tu_access_key"
export AWS_SECRET_ACCESS_KEY="tu_secret_key"
export AWS_REGION="us-east-1"
./scripts/deploy-web.sh aws apply
```

### Azure

```bash
export ARM_CLIENT_ID="tu_client_id"
export ARM_CLIENT_SECRET="tu_client_secret"
export ARM_TENANT_ID="tu_tenant_id"
export ARM_SUBSCRIPTION_ID="tu_subscription_id"
./scripts/deploy-web.sh azure apply
```

### Google Cloud

```bash
export GOOGLE_APPLICATION_CREDENTIALS="ruta/a/service-account.json"
export TF_VAR_gcp_project_id="mi-proyecto-gcp"
export TF_VAR_gcp_bucket_name="bruce-it-support-ia-site-unico"
./scripts/deploy-web.sh gcp apply
```

### DigitalOcean

```bash
export DIGITALOCEAN_TOKEN="tu_token"
export SPACES_ACCESS_KEY_ID="tu_spaces_key"
export SPACES_SECRET_ACCESS_KEY="tu_spaces_secret"
./scripts/deploy-web.sh digitalocean apply
```

### Huawei Cloud

```bash
export HUAWEICLOUD_ACCESS_KEY="tu_access_key"
export HUAWEICLOUD_SECRET_KEY="tu_secret_key"
export HUAWEICLOUD_PROJECT_NAME="tu_proyecto"
./scripts/deploy-web.sh huawei apply
```

### Docker (local)

Publica [`web/`](../../../web/index.html) en un contenedor Nginx local, montando la carpeta en solo lectura con [`modules/docker/nginx.conf`](modules/docker/nginx.conf). Por defecto escucha solo en `127.0.0.1:8080`:

```bash
cp infra/terraform/site/stacks/docker/.env.example \
   infra/terraform/site/stacks/docker/.env   # opcional: conexión al daemon

./scripts/deploy-web.sh docker plan
./scripts/deploy-web.sh docker apply
./scripts/deploy-web.sh docker output       # website_url = http://localhost:8080/
./scripts/deploy-web.sh docker destroy
```

Variables configurables en `terraform.tfvars` o vía `TF_VAR_*`: `docker_host_port` (8080), `docker_bind_address` (`127.0.0.1`; usar `0.0.0.0` para exponer en la red), `docker_image` (`nginx:1.27-alpine`), `docker_container_name` y `restart_policy`.

### Todos los destinos

```bash
./scripts/deploy-web.sh all validate   # solo formato + validate, sin credenciales ni daemon
./scripts/deploy-web.sh all apply      # requiere credenciales de las cinco nubes + Docker local
```

Cada stack mantiene su propio estado, por lo que `all` aplica seis despliegues independientes (incluido el contenedor Docker local).

## Dominio personalizado

- **AWS:** definí `domain_name` y `aws_route53_zone_id` (crea certificado ACM en `us-east-1`, registros de validación y alias A). Si ya tenés certificado, pasá `aws_certificate_arn` y opcionalmente `aws_route53_zone_id` para el registro.
- **Google Cloud:** definí `domain_name`; tras `apply`, tomá `load_balancer_ip` y creá un registro A para el dominio. El certificado gestionado puede tardar unos minutos en quedar activo.
- **DigitalOcean:** activá `enable_cdn = true`, definí `domain_name` y `do_cdn_certificate_name` con un certificado SSL ya cargado en DigitalOcean.
- **Azure:** `enable_cdn = true` expone el endpoint `*.azureedge.net`. Para dominio propio hay que validar la propiedad del dominio en Azure CDN.
- **Huawei:** apuntá un CNAME al dominio del bucket o configurá un CDN de Huawei delante del OBS.
- **Docker (local):** no gestiona dominio ni TLS; para exponerlo con dominio/HTTPS en local usá un proxy reverso (por ejemplo Caddy, Traefik o Nginx del host) apuntando a `http://127.0.0.1:8080`.

## Estado remoto

Por defecto cada stack usa estado local (`terraform.tfstate`, ignorado por git). Para trabajo en equipo o CI, configurá un backend remoto en el stack antes de `terraform init` (por ejemplo S3, Azure Storage, GCS, DigitalOcean Spaces u OBS compatibles con S3). El stack `docker` está pensado para uso local y normalmente mantiene su estado local.

En GitHub Actions podés definir el secreto `TF_BACKEND_BLOCK` con el bloque completo `terraform { backend "..." { ... } }`; el workflow [`_terraform-cloud.yml`](../../../.github/workflows/_terraform-cloud.yml) lo escribe como `_backend.tf` antes de `terraform init`. Sin backend remoto, el estado de un `apply` en CI queda efímero en el runner: configuralo antes de usar `apply`.

## CI/CD en GitHub Actions

- [`terraform.yml`](../../../.github/workflows/terraform.yml): en push/PR que toquen `infra/terraform/site/**` o `web/**`, ejecuta `terraform fmt -check -recursive`, `init -backend=false` y `validate` en los seis stacks (incluido `docker`). No requiere credenciales ni daemon Docker.
- [`deploy-web.yml`](../../../.github/workflows/deploy-web.yml): ejecución manual (`workflow_dispatch`) para las cinco nubes (Docker es solo local) con inputs `cloud` (`aws`, `azure`, `gcp`, `digitalocean`, `huawei` o `all`), `action` (`plan`, `apply`, `destroy`) y `domain_name` opcional. Según la nube, usa los secretos:

| Nube | Secretos |
|---|---|
| AWS | `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION` |
| Azure | `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID` |
| GCP | `GOOGLE_CREDENTIALS`, `GCP_PROJECT_ID` |
| DigitalOcean | `DIGITALOCEAN_TOKEN`, `SPACES_ACCESS_KEY_ID`, `SPACES_SECRET_ACCESS_KEY` |
| Huawei | `HUAWEICLOUD_ACCESS_KEY`, `HUAWEICLOUD_SECRET_KEY`, `HUAWEICLOUD_PROJECT_NAME`, `HUAWEICLOUD_REGION` |

## Actualizar o destruir

- **Actualizar contenido (nubes):** modificá archivos en `web/` y volvé a correr `./scripts/deploy-web.sh <nube> apply`. Terraform sube los cambios y elimina objetos que hayas quitado del directorio.
- **Actualizar contenido (Docker):** la carpeta `web/` está montada en el contenedor; los cambios se ven al recargar el navegador. `terraform apply` solo se necesita si cambiás puerto, imagen o configuración.
- **Destruir:** `./scripts/deploy-web.sh <destino> destroy`. En nubes, si el bucket tiene archivos extra, poné `force_destroy = true` en `terraform.tfvars` o vacialo antes. En Docker se elimina el contenedor (la imagen queda en caché local; podés borrarla con `docker image rm nginx:1.27-alpine`).

## Validación local

```bash
./scripts/deploy-web.sh all validate
```

No necesita credenciales de nube ni daemon Docker (solo descarga los providers de Terraform).

## Notas de seguridad y costos

- En AWS el bucket S3 es privado y CloudFront accede con OAC; en GCP, DigitalOcean y Huawei el bucket se publica con lectura pública porque no hay CDN obligatorio. **No subas información confidencial a `web/`**.
- En Docker el puerto se publica por defecto solo en `127.0.0.1` (`docker_bind_address`); cambiar a `0.0.0.0` expone el sitio en la red local. Requiere daemon Docker y no tiene costo de nube.
- Los valores por defecto minimizan costos: en Azure y DigitalOcean el CDN está desactivado (`enable_cdn = false`); en GCP el Load Balancer solo se crea si definís `domain_name`; en AWS CloudFront es parte del despliegue base.
- La política de precios del servicio se mantiene fuera del repositorio; ver [`README.md`](../../../README.md) y [`docs/INSTALACION.md`](../../../docs/INSTALACION.md).
