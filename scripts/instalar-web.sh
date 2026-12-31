#!/usr/bin/env bash
# =============================================================================
# Bruce IT Support IA · asistente de despliegue de la web
# -----------------------------------------------------------------------------
# Hace preguntas simples según el proveedor elegido, genera:
#   infra/terraform/site/stacks/<destino>/.env             (permisos 600, ignorado por git)
#   infra/terraform/site/stacks/<destino>/terraform.tfvars (ignorado por git)
# y luego valida, planifica y aplica con Terraform.
#
# Uso:
#   ./scripts/instalar-web.sh [aws|azure|gcp|digitalocean|huawei|docker|local]
#   ./scripts/instalar-web.sh --solo-local   # vista previa local sin Terraform
#
# Requisitos:
#   - bash, curl y python3 (solo si falta Terraform y hay que instalarlo)
#   - Terraform >= 1.5 (se descarga en ~/.local/bin si no está)
#   - Docker Engine/daemon activo si elegís el destino "docker"
# =============================================================================
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STACKS_DIR="$ROOT_DIR/infra/terraform/site/stacks"
DEPLOY_SCRIPT="$ROOT_DIR/scripts/deploy-web.sh"
export PATH="$HOME/.local/bin:$PATH"

say()  { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '  \033[32m[ok]\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m[aviso]\033[0m %s\n' "$*" >&2; }
err()  { printf '  \033[31m[error]\033[0m %s\n' "$*" >&2; }

usage() {
  cat <<'EOF'
Uso: scripts/instalar-web.sh [destino]

  destino : aws | azure | gcp | digitalocean | huawei | docker | local
            Si no se indica, muestra un menú para elegirlo.
            local (o --solo-local) valida web/ y lo sirve en local sin Terraform.

El asistente pide los datos del proveedor, guarda las credenciales en
infra/terraform/site/stacks/<destino>/.env (ignorado por git) y las variables
en terraform.tfvars, valida con Terraform y permite planificar, aplicar o
destruir el despliegue.

Ejemplos:
  ./scripts/instalar-web.sh
  ./scripts/instalar-web.sh docker
  ./scripts/instalar-web.sh aws
  ./scripts/instalar-web.sh local
  ./scripts/instalar-web.sh --solo-local
EOF
}

# ------------------------------------------------------------------- Utilidades
random_suffix() {
  local value
  value="$(printf '%04x' $((RANDOM % 65536)))"
  printf '%s' "$value"
}

# ---------------------------------------------------------------- Preguntas CLI
ask() {
  local prompt="$1" default="$2" input
  while true; do
    if [[ -n "$default" ]]; then
      if ! read -r -p "  $prompt [$default]: " input; then
        printf '\n  Entrada cancelada.\n' >&2
        return 1
      fi
    else
      if ! read -r -p "  $prompt: " input; then
        printf '\n  Entrada cancelada.\n' >&2
        return 1
      fi
    fi
    [[ -z "$input" ]] && input="$default"
    if [[ -n "$input" ]]; then
      printf '%s' "$input"
      return 0
    fi
    printf '  Este valor es obligatorio.\n' >&2
  done
}

ask_optional() {
  local prompt="$1" default="$2" input
  if [[ -n "$default" ]]; then
    if ! read -r -p "  $prompt [$default]: " input; then
      printf '\n  Entrada cancelada.\n' >&2
      return 1
    fi
  else
    if ! read -r -p "  $prompt: " input; then
      printf '\n  Entrada cancelada.\n' >&2
      return 1
    fi
  fi
  [[ -z "$input" ]] && input="$default"
  printf '%s' "$input"
}

ask_secret() {
  local prompt="$1" default="$2" input
  while true; do
    if [[ -n "$default" ]]; then
      if ! read -r -s -p "  $prompt [Enter para conservar el actual]: " input; then
        printf '\n  Entrada cancelada.\n' >&2
        return 1
      fi
    else
      if ! read -r -s -p "  $prompt: " input; then
        printf '\n  Entrada cancelada.\n' >&2
        return 1
      fi
    fi
    printf '\n' >&2
    [[ -z "$input" ]] && input="$default"
    if [[ -n "$input" ]]; then
      printf '%s' "$input"
      return 0
    fi
    printf '  Este valor es obligatorio.\n' >&2
  done
}

ask_yes_no() {
  local prompt="$1" default="$2" hint input lc
  if [[ "$default" == "s" ]]; then hint="S/n"; else hint="s/N"; fi
  while true; do
    if ! read -r -p "  $prompt [$hint]: " input; then
      printf '\n  Entrada cancelada.\n' >&2
      return 1
    fi
    [[ -z "$input" ]] && input="$default"
    lc="$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]')"
    case "$lc" in
      s|si|sí|y|yes) printf 's'; return 0 ;;
      n|no) printf 'n'; return 0 ;;
      *) printf '  Respondé s o n.\n' >&2 ;;
    esac
  done
}

ask_validated() {
  local prompt="$1" default="$2" regex="$3" errmsg="$4" input
  while true; do
    input="$(ask_optional "$prompt" "$default")"
    if [[ "$input" =~ $regex ]]; then
      printf '%s' "$input"
      return 0
    fi
    printf '  %s\n' "$errmsg" >&2
  done
}

ask_domain() {
  local prompt="$1" default="$2" input
  while true; do
    input="$(ask_optional "$prompt" "$default")"
    if [[ -z "$input" || "$input" =~ ^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)+$ ]]; then
      printf '%s' "$input"
      return 0
    fi
    printf '  Dominio inválido (ej.: www.ejemplo.com). Dejalo vacío para no usar dominio propio.\n' >&2
  done
}

ask_port() {
  local prompt="$1" default="$2" input
  while true; do
    input="$(ask_optional "$prompt" "$default")"
    if [[ "$input" =~ ^[1-9][0-9]*$ ]] && (( input >= 1 && input <= 65535 )); then
      printf '%s' "$input"
      return 0
    fi
    printf '  Puerto inválido (usá un número entre 1 y 65535).\n' >&2
  done
}

port_in_use() {
  local port="$1"
  (echo >"/dev/tcp/127.0.0.1/$port") >/dev/null 2>&1
}

suggest_free_port() {
  local port="${1:-8080}"
  while (( port < 65535 )) && port_in_use "$port"; do
    port=$((port + 1))
  done
  printf '%s' "$port"
}

# ------------------------------------------------------ Lectura de configuración
env_get_file() {
  local file="$1" key="$2" line k v
  [[ -f "$file" ]] || return 0
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    line="${line#"${line%%[![:space:]]*}"}"
    [[ -z "$line" || "$line" == \#* ]] && continue
    [[ "$line" == export\ * ]] && line="${line#export }"
    [[ "$line" == *=* ]] || continue
    k="${line%%=*}"
    v="${line#*=}"
    k="${k//[[:space:]]/}"
    if [[ "$k" == "$key" ]]; then
      if [[ "$v" =~ ^\"(.*)\"$ ]]; then
        v="${BASH_REMATCH[1]}"
      elif [[ "$v" =~ ^\'(.*)\'$ ]]; then
        v="${BASH_REMATCH[1]}"
      fi
      printf '%s' "$v"
      return 0
    fi
  done < "$file"
}

tfvars_get() {
  local file="$1" key="$2" line
  [[ -f "$file" ]] || return 0
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    line="${line#"${line%%[![:space:]]*}"}"
    [[ -z "$line" || "$line" == \#* ]] && continue
    if [[ "$line" =~ ^${key}[[:space:]]*=[[:space:]]*\"(.*)\"[[:space:]]*$ ]]; then
      printf '%s' "${BASH_REMATCH[1]}"
      return 0
    fi
    if [[ "$line" =~ ^${key}[[:space:]]*=[[:space:]]*([0-9]+)[[:space:]]*$ ]]; then
      printf '%s' "${BASH_REMATCH[1]}"
      return 0
    fi
    if [[ "$line" =~ ^${key}[[:space:]]*=[[:space:]]*(true|false)[[:space:]]*$ ]]; then
      printf '%s' "${BASH_REMATCH[1]}"
      return 0
    fi
  done < "$file"
}

clean_default() {
  local value="${1:-}"
  case "$value" in
    tu_*|/ruta/a/*|mi-proyecto-gcp|*cambiar|bruceitsupportiacambiar) printf '' ;;
    *) printf '%s' "$value" ;;
  esac
}

cur_env() {
  clean_default "$(env_get_file "$ENV_FILE" "$1")"
}

cur_tfvars() {
  clean_default "$(tfvars_get "$TFVARS_FILE" "$1")"
}

normalize_bool() {
  if [[ "${1:-}" == "true" ]]; then printf 'true'; else printf 'false'; fi
}

bool_to_yn() {
  if [[ "${1:-false}" == "true" ]]; then printf 's'; else printf 'n'; fi
}

# ------------------------------------------------------------- Escritura de archivos
hcl_str() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//\"/\\\"}"
  printf '"%s"' "$value"
}

env_pair() {
  local key="$1" value="$2"
  if [[ "$value" == *[[:space:]]* ]]; then
    printf '%s="%s"\n' "$key" "$value"
  else
    printf '%s=%s\n' "$key" "$value"
  fi
}

write_env_header() {
  printf '# Generado por scripts/instalar-web.sh\n'
  printf '# Archivo local ignorado por git: no lo compartas ni lo subas al repositorio.\n\n'
}

finish_config_files() {
  # terraform fmt deja el tfvars con el formato canónico que exige
  # `terraform fmt -check` en la validación y en CI.
  terraform -chdir="$STACK_DIR" fmt terraform.tfvars >/dev/null
  chmod 600 "$ENV_FILE"
  chmod 644 "$TFVARS_FILE"
  ok "Credenciales guardadas en $ENV_FILE (permisos 600, ignorado por git)"
  ok "Variables guardadas en $TFVARS_FILE (ignorado por git)"
}

# --------------------------------------------------------------- Prerrequisitos
ensure_terraform() {
  if command -v terraform >/dev/null 2>&1; then
    ok "$(terraform version | head -n1)"
    return 0
  fi

  say "Terraform no está instalado; descargando en ~/.local/bin"
  local version="${TF_VERSION:-1.17.3}" os_name tf_arch tmp_dir tf_url
  os_name="$(uname -s | tr '[:upper:]' '[:lower:]')"
  case "$(uname -m)" in
    x86_64|amd64) tf_arch="amd64" ;;
    aarch64|arm64) tf_arch="arm64" ;;
    *) tf_arch="" ;;
  esac

  if [[ -z "$tf_arch" || ( "$os_name" != "linux" && "$os_name" != "darwin" ) ]]; then
    err "Sistema no soportado para descarga automática. Instalá Terraform desde https://developer.hashicorp.com/terraform/install"
    exit 1
  fi
  if ! command -v curl >/dev/null 2>&1 || ! command -v python3 >/dev/null 2>&1; then
    err "Se necesitan curl y python3 para instalar Terraform automáticamente."
    exit 1
  fi

  tmp_dir="$(mktemp -d)"
  tf_url="https://releases.hashicorp.com/terraform/${version}/terraform_${version}_${os_name}_${tf_arch}.zip"
  if ! curl -fsSL "$tf_url" -o "$tmp_dir/terraform.zip"; then
    rm -rf "$tmp_dir"
    err "No se pudo descargar Terraform $version. Revisá tu conexión o instalalo manualmente."
    exit 1
  fi
  python3 -m zipfile -e "$tmp_dir/terraform.zip" "$tmp_dir"
  mkdir -p "$HOME/.local/bin"
  install -m 0755 "$tmp_dir/terraform" "$HOME/.local/bin/terraform"
  rm -rf "$tmp_dir"
  export PATH="$HOME/.local/bin:$PATH"
  ok "$(terraform version | head -n1) instalado en ~/.local/bin"
}

# --------------------------------------------------------------------- Menú
select_target() {
  printf '¿Dónde querés desplegar la web?\n' >&2
  printf '  1) AWS (S3 + CloudFront)\n' >&2
  printf '  2) Azure (Storage Account + Static Website)\n' >&2
  printf '  3) Google Cloud (Cloud Storage + HTTPS opcional)\n' >&2
  printf '  4) DigitalOcean (Spaces + CDN opcional)\n' >&2
  printf '  5) Huawei Cloud (OBS)\n' >&2
  printf '  6) Docker local con Terraform (Nginx en tu máquina)\n' >&2
  printf '  7) Probar en local sin Terraform (vista previa con Python o Docker directo)\n' >&2
  local opt
  while true; do
    if ! read -r -p "  Opción [1-7]: " opt; then
      printf '\n  Entrada cancelada.\n' >&2
      exit 1
    fi
    case "$opt" in
      1|aws) printf 'aws'; return 0 ;;
      2|azure) printf 'azure'; return 0 ;;
      3|gcp|google) printf 'gcp'; return 0 ;;
      4|digitalocean|do) printf 'digitalocean'; return 0 ;;
      5|huawei) printf 'huawei'; return 0 ;;
      6|docker) printf 'docker'; return 0 ;;
      7|local|preview) printf 'local'; return 0 ;;
      *) printf '  Opción inválida. Elegí un número del 1 al 7.\n' >&2 ;;
    esac
  done
}

# -------------------------------------------------------------------- AWS
configure_aws() {
  say "Configuración de AWS"

  AWS_ACCESS_KEY_ID="$(ask_secret "AWS Access Key ID" "$(cur_env AWS_ACCESS_KEY_ID)")"
  AWS_SECRET_ACCESS_KEY="$(ask_secret "AWS Secret Access Key" "$(cur_env AWS_SECRET_ACCESS_KEY)")"

  local default_region
  default_region="$(cur_env AWS_REGION)"
  [[ -z "$default_region" ]] && default_region="us-east-1"
  AWS_REGION="$(ask_validated "Región de AWS" "$default_region" '^[a-z]{2}-[a-z]+-[0-9]+$' "Región inválida (ej.: us-east-1).")"

  local default_bucket
  default_bucket="$(cur_tfvars aws_bucket_name)"
  [[ -z "$default_bucket" ]] && default_bucket="bruce-it-support-ia-$(random_suffix)"
  AWS_BUCKET="$(ask_validated "Nombre único del bucket S3" "$default_bucket" '^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$' "Bucket inválido: 3-63 caracteres, minúsculas, números, puntos o guiones.")"

  AWS_DOMAIN="$(ask_domain "Dominio personalizado (vacío = usar URL de CloudFront)" "$(cur_tfvars domain_name)")"
  AWS_ROUTE53=""
  AWS_CERT=""
  if [[ -n "$AWS_DOMAIN" ]]; then
    AWS_ROUTE53="$(ask_optional "Hosted Zone ID de Route 53 (opcional)" "$(cur_tfvars aws_route53_zone_id)")"
    AWS_CERT="$(ask_optional "ARN de certificado ACM en us-east-1 (opcional)" "$(cur_tfvars aws_certificate_arn)")"
    if [[ -z "$AWS_ROUTE53" && -z "$AWS_CERT" ]]; then
      warn "Sin Hosted Zone ni certificado ACM no se puede usar el dominio personalizado; se usará la URL de CloudFront."
      AWS_DOMAIN=""
    fi
  fi

  local default_versioning
  default_versioning="$(bool_to_yn "$(normalize_bool "$(cur_tfvars enable_versioning)")")"
  AWS_VERSIONING="$(ask_yes_no "¿Activar versionado del bucket S3?" "$default_versioning")"
  local versioning_bool
  versioning_bool="$(normalize_bool "$([[ "$AWS_VERSIONING" == "s" ]] && printf true || printf false)")"
  local force_destroy
  force_destroy="$(normalize_bool "$(cur_tfvars force_destroy)")"
  local price_class
  price_class="$(cur_tfvars price_class)"
  [[ -z "$price_class" ]] && price_class="PriceClass_100"

  {
    write_env_header
    env_pair AWS_ACCESS_KEY_ID "$AWS_ACCESS_KEY_ID"
    env_pair AWS_SECRET_ACCESS_KEY "$AWS_SECRET_ACCESS_KEY"
    env_pair AWS_REGION "$AWS_REGION"
  } > "$ENV_FILE"

  {
    printf '# Generado por scripts/instalar-web.sh\n\n'
    printf 'aws_region      = %s\n' "$(hcl_str "$AWS_REGION")"
    printf 'aws_bucket_name = %s\n\n' "$(hcl_str "$AWS_BUCKET")"
    printf 'domain_name          = %s\n' "$(hcl_str "$AWS_DOMAIN")"
    printf 'aws_route53_zone_id  = %s\n' "$(hcl_str "$AWS_ROUTE53")"
    printf 'aws_certificate_arn  = %s\n\n' "$(hcl_str "$AWS_CERT")"
    printf 'force_destroy     = %s\n' "$force_destroy"
    printf 'enable_versioning = %s\n' "$versioning_bool"
    printf 'price_class       = %s\n' "$(hcl_str "$price_class")"
  } > "$TFVARS_FILE"

  finish_config_files
  SUMMARY_LINES=(
    "Bucket S3: $AWS_BUCKET ($AWS_REGION)"
    "URL esperada: $( [[ -n "$AWS_DOMAIN" ]] && printf 'https://%s/' "$AWS_DOMAIN" || printf 'https://<distribución>.cloudfront.net/' )"
  )
}

# ------------------------------------------------------------------ Azure
configure_azure() {
  say "Configuración de Azure"

  local use_cli default_cli existing_client
  existing_client="$(cur_env ARM_CLIENT_ID)"
  default_cli="n"
  use_cli="$(ask_yes_no "¿Usar Azure CLI (az login) en lugar de Service Principal?" "$default_cli")"

  if [[ "$use_cli" == "s" ]]; then
    if ! command -v az >/dev/null 2>&1; then
      warn "No se encontró el comando 'az'. Terraform usará Azure CLI/Managed Identity solo si hay credenciales disponibles."
    fi
    {
      write_env_header
      printf '# Autenticación por Azure CLI (az login) o Managed Identity.\n'
      printf '# No se guardan credenciales ARM en este archivo.\n'
    } > "$ENV_FILE"
  else
    ARM_CLIENT_ID="$(ask "ARM Client ID" "$existing_client")"
    ARM_CLIENT_SECRET="$(ask_secret "ARM Client Secret" "$(cur_env ARM_CLIENT_SECRET)")"
    ARM_TENANT_ID="$(ask "ARM Tenant ID" "$(cur_env ARM_TENANT_ID)")"
    ARM_SUBSCRIPTION_ID="$(ask "ARM Subscription ID" "$(cur_env ARM_SUBSCRIPTION_ID)")"
    {
      write_env_header
      env_pair ARM_CLIENT_ID "$ARM_CLIENT_ID"
      env_pair ARM_CLIENT_SECRET "$ARM_CLIENT_SECRET"
      env_pair ARM_TENANT_ID "$ARM_TENANT_ID"
      env_pair ARM_SUBSCRIPTION_ID "$ARM_SUBSCRIPTION_ID"
    } > "$ENV_FILE"
  fi

  local default_rg default_location default_sa
  default_rg="$(cur_tfvars azure_resource_group_name)"
  [[ -z "$default_rg" ]] && default_rg="rg-bruce-it-support-ia"
  AZ_RG="$(ask_validated "Nombre del resource group" "$default_rg" '^[A-Za-z0-9._()-]{1,90}$' "Nombre inválido: solo letras, números, puntos, guiones, guiones bajos y paréntesis.")"

  default_location="$(cur_tfvars azure_location)"
  [[ -z "$default_location" ]] && default_location="eastus"
  AZ_LOCATION="$(ask_validated "Región de Azure" "$default_location" '^[a-z0-9]+$' "Región inválida (ej.: eastus, westeurope).")"

  default_sa="$(cur_tfvars azure_storage_account_name)"
  [[ -z "$default_sa" ]] && default_sa="bruceitsupportia$(random_suffix)"
  AZ_STORAGE="$(ask_validated "Storage Account (minúsculas y números, 3-24)" "$default_sa" '^[a-z0-9]{3,24}$' "Nombre inválido: solo minúsculas y números, entre 3 y 24 caracteres.")"

  local default_cdn
  default_cdn="$(bool_to_yn "$(normalize_bool "$(cur_tfvars enable_cdn)")")"
  AZ_CDN="$(ask_yes_no "¿Activar Azure CDN?" "$default_cdn")"
  local cdn_bool cdn_sku
  cdn_bool="$(normalize_bool "$([[ "$AZ_CDN" == "s" ]] && printf true || printf false)")"
  cdn_sku="$(cur_tfvars cdn_sku)"
  [[ -z "$cdn_sku" ]] && cdn_sku="Standard_Microsoft"

  {
    printf '# Generado por scripts/instalar-web.sh\n\n'
    printf 'azure_resource_group_name  = %s\n' "$(hcl_str "$AZ_RG")"
    printf 'azure_location             = %s\n' "$(hcl_str "$AZ_LOCATION")"
    printf 'azure_storage_account_name = %s\n\n' "$(hcl_str "$AZ_STORAGE")"
    printf 'enable_cdn = %s\n' "$cdn_bool"
    printf 'cdn_sku    = %s\n' "$(hcl_str "$cdn_sku")"
  } > "$TFVARS_FILE"

  finish_config_files
  SUMMARY_LINES=(
    "Resource group: $AZ_RG ($AZ_LOCATION)"
    "Storage Account: $AZ_STORAGE"
    "URL esperada: https://${AZ_STORAGE}.z13.web.core.windows.net/"
  )
}

# -------------------------------------------------------------------- GCP
configure_gcp() {
  say "Configuración de Google Cloud"

  local default_creds creds
  default_creds="$(cur_env GOOGLE_APPLICATION_CREDENTIALS)"
  if [[ -n "$default_creds" && ! -f "$default_creds" ]]; then
    default_creds=""
  fi
  while true; do
    creds="$(ask_optional "Ruta al JSON del service account (vacío = usar gcloud ADC)" "$default_creds")"
    if [[ -z "$creds" ]]; then
      break
    fi
    creds="${creds/#\~/$HOME}"
    if [[ -f "$creds" && -r "$creds" ]]; then
      break
    fi
    printf '  No se encontró o no se puede leer: %s\n' "$creds" >&2
  done
  GCP_CREDS="$creds"

  local default_project
  default_project="$(cur_env TF_VAR_gcp_project_id)"
  [[ -z "$default_project" ]] && default_project="$(cur_tfvars gcp_project_id)"
  GCP_PROJECT="$(ask_validated "ID del proyecto de GCP" "$default_project" '^[a-z][a-z0-9-]{4,28}[a-z0-9]$' "Project ID inválido: 6-30 caracteres, minúsculas, números o guiones, empieza con letra y termina en letra o número.")"

  local default_region default_location default_bucket
  default_region="$(cur_tfvars gcp_region)"
  [[ -z "$default_region" ]] && default_region="us-central1"
  GCP_REGION="$(ask_validated "Región de GCP" "$default_region" '^[a-z]+-[a-z]+[0-9]+$' "Región inválida (ej.: us-central1).")"

  default_location="$(cur_tfvars gcp_location)"
  [[ -z "$default_location" ]] && default_location="US"
  GCP_LOCATION="$(ask_validated "Ubicación del bucket (US, EU o región)" "$default_location" '^[A-Za-z0-9-]+$' "Ubicación inválida (ej.: US, EU, us-central1).")"

  default_bucket="$(cur_tfvars gcp_bucket_name)"
  [[ -z "$default_bucket" ]] && default_bucket="bruce-it-support-ia-$(random_suffix)"
  GCP_BUCKET="$(ask_validated "Nombre único del bucket GCS" "$default_bucket" '^[a-z0-9][a-z0-9._-]{1,61}[a-z0-9]$' "Bucket inválido: 3-63 caracteres, minúsculas, números, puntos, guiones o guiones bajos.")"

  GCP_DOMAIN="$(ask_domain "Dominio personalizado (vacío = URL del bucket)" "$(cur_tfvars domain_name)")"
  local force_destroy
  force_destroy="$(normalize_bool "$(cur_tfvars force_destroy)")"

  {
    write_env_header
    if [[ -n "$GCP_CREDS" ]]; then
      env_pair GOOGLE_APPLICATION_CREDENTIALS "$GCP_CREDS"
    else
      printf '# Sin GOOGLE_APPLICATION_CREDENTIALS: se usará Application Default Credentials (gcloud auth application-default login).\n'
    fi
  } > "$ENV_FILE"

  {
    printf '# Generado por scripts/instalar-web.sh\n\n'
    printf 'gcp_project_id  = %s\n' "$(hcl_str "$GCP_PROJECT")"
    printf 'gcp_region      = %s\n' "$(hcl_str "$GCP_REGION")"
    printf 'gcp_location    = %s\n' "$(hcl_str "$GCP_LOCATION")"
    printf 'gcp_bucket_name = %s\n\n' "$(hcl_str "$GCP_BUCKET")"
    printf 'domain_name   = %s\n' "$(hcl_str "$GCP_DOMAIN")"
    printf 'force_destroy = %s\n' "$force_destroy"
  } > "$TFVARS_FILE"

  finish_config_files
  SUMMARY_LINES=(
    "Proyecto: $GCP_PROJECT"
    "Bucket: $GCP_BUCKET ($GCP_LOCATION)"
    "URL esperada: $( [[ -n "$GCP_DOMAIN" ]] && printf 'https://%s/ (requiere apuntar DNS al load_balancer_ip)' "$GCP_DOMAIN" || printf 'https://storage.googleapis.com/%s/index.html' "$GCP_BUCKET" )"
  )
}

# ----------------------------------------------------------- DigitalOcean
configure_digitalocean() {
  say "Configuración de DigitalOcean"

  DO_TOKEN="$(ask_secret "DIGITALOCEAN_TOKEN (token personal)" "$(cur_env DIGITALOCEAN_TOKEN)")"
  DO_SPACES_KEY="$(ask_secret "SPACES_ACCESS_KEY_ID" "$(cur_env SPACES_ACCESS_KEY_ID)")"
  DO_SPACES_SECRET="$(ask_secret "SPACES_SECRET_ACCESS_KEY" "$(cur_env SPACES_SECRET_ACCESS_KEY)")"

  local default_region default_bucket
  default_region="$(cur_tfvars do_region)"
  [[ -z "$default_region" ]] && default_region="nyc3"
  DO_REGION="$(ask_validated "Región de Spaces" "$default_region" '^[a-z0-9-]+$' "Región inválida (ej.: nyc3, ams3, fra1).")"

  default_bucket="$(cur_tfvars do_bucket_name)"
  [[ -z "$default_bucket" ]] && default_bucket="bruce-it-support-ia-$(random_suffix)"
  DO_BUCKET="$(ask_validated "Nombre del Space" "$default_bucket" '^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$' "Nombre inválido: 3-63 caracteres, minúsculas, números o guiones.")"

  local default_cdn
  default_cdn="$(bool_to_yn "$(normalize_bool "$(cur_tfvars enable_cdn)")")"
  DO_CDN="$(ask_yes_no "¿Activar CDN de DigitalOcean?" "$default_cdn")"

  DO_DOMAIN=""
  DO_CERT=""
  if [[ "$DO_CDN" == "s" ]]; then
    DO_DOMAIN="$(ask_domain "Dominio personalizado para el CDN (opcional)" "$(cur_tfvars domain_name)")"
    if [[ -n "$DO_DOMAIN" ]]; then
      DO_CERT="$(ask_optional "Nombre del certificado SSL en DigitalOcean (opcional)" "$(cur_tfvars do_cdn_certificate_name)")"
    fi
  fi

  local cdn_bool force_destroy
  cdn_bool="$(normalize_bool "$([[ "$DO_CDN" == "s" ]] && printf true || printf false)")"
  force_destroy="$(normalize_bool "$(cur_tfvars force_destroy)")"

  {
    write_env_header
    env_pair DIGITALOCEAN_TOKEN "$DO_TOKEN"
    env_pair SPACES_ACCESS_KEY_ID "$DO_SPACES_KEY"
    env_pair SPACES_SECRET_ACCESS_KEY "$DO_SPACES_SECRET"
  } > "$ENV_FILE"

  {
    printf '# Generado por scripts/instalar-web.sh\n\n'
    printf 'do_region      = %s\n' "$(hcl_str "$DO_REGION")"
    printf 'do_bucket_name = %s\n\n' "$(hcl_str "$DO_BUCKET")"
    printf 'domain_name             = %s\n' "$(hcl_str "$DO_DOMAIN")"
    printf 'do_cdn_certificate_name = %s\n' "$(hcl_str "$DO_CERT")"
    printf 'enable_cdn              = %s\n' "$cdn_bool"
    printf 'force_destroy           = %s\n' "$force_destroy"
  } > "$TFVARS_FILE"

  finish_config_files
  SUMMARY_LINES=(
    "Space: $DO_BUCKET ($DO_REGION)"
    "URL esperada: $( [[ -n "$DO_DOMAIN" ]] && printf 'https://%s/' "$DO_DOMAIN" || printf 'https://%s.%s.digitaloceanspaces.com/index.html' "$DO_BUCKET" "$DO_REGION" )"
  )
}

# ------------------------------------------------------------ Huawei Cloud
configure_huawei() {
  say "Configuración de Huawei Cloud"

  HW_ACCESS_KEY="$(ask_secret "HUAWEICLOUD_ACCESS_KEY" "$(cur_env HUAWEICLOUD_ACCESS_KEY)")"
  HW_SECRET_KEY="$(ask_secret "HUAWEICLOUD_SECRET_KEY" "$(cur_env HUAWEICLOUD_SECRET_KEY)")"
  HW_PROJECT="$(ask "HUAWEICLOUD_PROJECT_NAME (o ID del proyecto)" "$(cur_env HUAWEICLOUD_PROJECT_NAME)")"

  local default_region default_bucket
  default_region="$(cur_env HUAWEICLOUD_REGION)"
  [[ -z "$default_region" ]] && default_region="$(cur_tfvars huawei_region)"
  [[ -z "$default_region" ]] && default_region="la-north-2"
  HW_REGION="$(ask_validated "Región de Huawei Cloud" "$default_region" '^[a-z]+-[a-z]+-[0-9]+$' "Región inválida (ej.: la-north-2, cn-north-4).")"

  default_bucket="$(cur_tfvars huawei_bucket_name)"
  [[ -z "$default_bucket" ]] && default_bucket="bruce-it-support-ia-$(random_suffix)"
  HW_BUCKET="$(ask_validated "Nombre único del bucket OBS" "$default_bucket" '^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$' "Bucket inválido: 3-63 caracteres, minúsculas, números o guiones.")"

  local force_destroy
  force_destroy="$(normalize_bool "$(cur_tfvars force_destroy)")"

  {
    write_env_header
    env_pair HUAWEICLOUD_ACCESS_KEY "$HW_ACCESS_KEY"
    env_pair HUAWEICLOUD_SECRET_KEY "$HW_SECRET_KEY"
    env_pair HUAWEICLOUD_PROJECT_NAME "$HW_PROJECT"
    env_pair HUAWEICLOUD_REGION "$HW_REGION"
  } > "$ENV_FILE"

  {
    printf '# Generado por scripts/instalar-web.sh\n\n'
    printf 'huawei_region      = %s\n' "$(hcl_str "$HW_REGION")"
    printf 'huawei_bucket_name = %s\n\n' "$(hcl_str "$HW_BUCKET")"
    printf 'force_destroy = %s\n' "$force_destroy"
  } > "$TFVARS_FILE"

  finish_config_files
  SUMMARY_LINES=(
    "Bucket OBS: $HW_BUCKET ($HW_REGION)"
    "URL esperada: https://${HW_BUCKET}.obs.${HW_REGION}.myhuaweicloud.com/index.html"
  )
}

# ----------------------------------------------------------------- Docker
configure_docker() {
  say "Configuración de Docker local"

  if ! command -v docker >/dev/null 2>&1; then
    err "Docker no está instalado. Instalalo desde https://docs.docker.com/engine/install/ y volvé a ejecutar el script."
    exit 1
  fi
  if ! docker info >/dev/null 2>&1; then
    err "El daemon de Docker no está activo o tu usuario no tiene permisos para usar el socket."
    exit 1
  fi
  ok "Docker disponible"

  local existing_port default_port
  existing_port="$(cur_tfvars docker_host_port)"
  if [[ -n "$existing_port" ]]; then
    default_port="$existing_port"
  else
    default_port="$(suggest_free_port 8080)"
    if [[ "$default_port" != "8080" ]]; then
      printf '  Nota: el puerto 8080 está ocupado; se sugiere el %s.\n' "$default_port" >&2
    fi
  fi

  while true; do
    DOCKER_PORT="$(ask_port "Puerto local para la web" "$default_port")"
    if port_in_use "$DOCKER_PORT"; then
      if [[ -n "$existing_port" && "$DOCKER_PORT" == "$existing_port" ]]; then
        printf '  El puerto %s ya está en uso (puede ser el contenedor ya desplegado); se conserva.\n' "$DOCKER_PORT" >&2
        break
      fi
      printf '  El puerto %s ya está en uso. Probá con otro.\n' "$DOCKER_PORT" >&2
      default_port="$(suggest_free_port $((DOCKER_PORT + 1)))"
      continue
    fi
    break
  done

  local default_bind default_container default_image default_restart
  default_bind="$(cur_tfvars docker_bind_address)"
  [[ -z "$default_bind" ]] && default_bind="127.0.0.1"
  DOCKER_BIND="$(ask_validated "Dirección local donde escuchar (127.0.0.1 = solo local; 0.0.0.0 = red local)" "$default_bind" '^[A-Za-z0-9.:-]+$' "Dirección inválida (ej.: 127.0.0.1).")"

  default_container="$(cur_tfvars docker_container_name)"
  [[ -z "$default_container" ]] && default_container="bruce-it-support-ia-site"
  DOCKER_CONTAINER="$(ask_validated "Nombre del contenedor" "$default_container" '^[a-zA-Z0-9][a-zA-Z0-9_.-]*$' "Nombre inválido: letras, números, puntos, guiones y guiones bajos.")"

  default_image="$(cur_tfvars docker_image)"
  [[ -z "$default_image" ]] && default_image="nginx:1.27-alpine"
  DOCKER_IMAGE="$(ask_validated "Imagen de Nginx" "$default_image" '^[a-zA-Z0-9][a-zA-Z0-9._/:-]*$' "Imagen inválida (ej.: nginx:1.27-alpine).")"

  default_restart="$(cur_tfvars restart_policy)"
  [[ -z "$default_restart" ]] && default_restart="unless-stopped"
  DOCKER_RESTART="$(ask_validated "Política de reinicio (no, on-failure, always, unless-stopped)" "$default_restart" '^(no|on-failure|always|unless-stopped)$' "Valor inválido: no, on-failure, always o unless-stopped.")"

  local docker_host_val docker_context_val
  docker_host_val="$(env_get_file "$ENV_FILE" DOCKER_HOST)"
  docker_context_val="$(env_get_file "$ENV_FILE" DOCKER_CONTEXT)"

  {
    write_env_header
    if [[ -n "$docker_host_val" ]]; then
      env_pair DOCKER_HOST "$docker_host_val"
    else
      printf '# DOCKER_HOST no definido: se usa el socket local de Docker.\n'
    fi
    if [[ -n "$docker_context_val" ]]; then
      env_pair DOCKER_CONTEXT "$docker_context_val"
    fi
  } > "$ENV_FILE"

  {
    printf '# Generado por scripts/instalar-web.sh\n\n'
    printf 'docker_container_name = %s\n' "$(hcl_str "$DOCKER_CONTAINER")"
    printf 'docker_image          = %s\n' "$(hcl_str "$DOCKER_IMAGE")"
    printf 'docker_host_port      = %s\n' "$DOCKER_PORT"
    printf 'docker_bind_address   = %s\n' "$(hcl_str "$DOCKER_BIND")"
    printf 'restart_policy        = %s\n' "$(hcl_str "$DOCKER_RESTART")"
  } > "$TFVARS_FILE"

  finish_config_files
  SUMMARY_LINES=(
    "Contenedor: $DOCKER_CONTAINER (imagen $DOCKER_IMAGE)"
    "URL esperada: http://localhost:${DOCKER_PORT}/ (escucha en ${DOCKER_BIND})"
  )
}

# ------------------------------------------------------- Vista previa local
run_local_preview() {
  say "Vista previa local sin Terraform"
  local server_script="$ROOT_DIR/scripts/servir-web.sh"
  if [[ ! -f "$ROOT_DIR/web/index.html" ]]; then
    err "No existe $ROOT_DIR/web/index.html"
    exit 1
  fi
  if [[ ! -x "$server_script" ]]; then
    err "No se encontró $server_script"
    exit 1
  fi

  if command -v python3 >/dev/null 2>&1; then
    say "Validando el paquete web"
    if python3 "$ROOT_DIR/scripts/check-web.py"; then
      ok "Paquete web válido"
    else
      err "La validación del paquete web falló; corregí los errores antes de previsualizar."
      exit 1
    fi
  else
    warn "No se encontró python3; se omite check-web.py y se intentará servir con Docker."
  fi

  local default_port port motor abrir
  default_port="$(suggest_free_port 8080)"
  port="$(ask_port "Puerto local para la vista previa" "$default_port")"
  motor="$(ask_validated "Motor del servidor (auto = python3 si está, si no Docker)" "auto" '^(auto|python|docker)$' "Valor inválido: auto, python o docker.")"
  abrir="$(ask_yes_no "¿Abrir el navegador al iniciar?" "n")"

  local args=(--puerto "$port" --motor "$motor")
  if [[ "$abrir" == "s" ]]; then
    args+=(--abrir)
  fi
  say "Iniciando servidor local"
  printf '  Ctrl+C para detenerlo y volver al asistente.\n'
  "$server_script" "${args[@]}" || true
  ok "Vista previa local finalizada."
}

# ------------------------------------------------------------------ Acciones
run_validate() {
  say "Validando la configuración de Terraform"
  "$DEPLOY_SCRIPT" "$TARGET" validate
  ok "Configuración válida"
}

choose_action() {
  printf '\n¿Qué querés hacer ahora?\n' >&2
  printf '  1) Solo validar y salir\n' >&2
  printf '  2) Planificar (muestra qué se creará, no aplica)\n' >&2
  printf '  3) Planificar y aplicar ahora (instalación automática)\n' >&2
  printf '  4) Destruir la infraestructura ya creada\n' >&2
  local opt
  while true; do
    if ! read -r -p "  Opción [1-4] (Enter = 3): " opt; then
      printf '\n  Entrada cancelada.\n' >&2
      return 1
    fi
    [[ -z "$opt" ]] && opt="3"
    case "$opt" in
      1|2|3|4) printf '%s' "$opt"; return 0 ;;
      *) printf '  Opción inválida. Elegí un número del 1 al 4.\n' >&2 ;;
    esac
  done
}

main() {
  if [[ $# -gt 1 ]]; then
    err "Demasiados argumentos."
    usage >&2
    exit 1
  fi

  local arg="${1:-}"
  case "$arg" in
    -h|--help)
      usage
      exit 0
      ;;
    ""|aws|azure|gcp|digitalocean|huawei|docker|local|--solo-local) ;;
    *)
      err "Destino desconocido: $arg"
      usage >&2
      exit 1
      ;;
  esac

  say "Bruce IT Support IA · asistente de despliegue de la web"
  printf '  Responde las preguntas; los valores entre corchetes son los sugeridos.\n'

  if [[ -n "$arg" ]]; then
    TARGET="$arg"
    if [[ "$TARGET" == "--solo-local" ]]; then
      TARGET="local"
    fi
  else
    TARGET="$(select_target)"
  fi

  if [[ "$TARGET" == "local" ]]; then
    run_local_preview
    exit 0
  fi

  if [[ ! -x "$DEPLOY_SCRIPT" ]]; then
    err "No se encontró $DEPLOY_SCRIPT"
    exit 1
  fi

  say "Verificando Terraform"
  ensure_terraform

  STACK_DIR="$STACKS_DIR/$TARGET"
  ENV_FILE="$STACK_DIR/.env"
  TFVARS_FILE="$STACK_DIR/terraform.tfvars"
  if [[ ! -d "$STACK_DIR" ]]; then
    err "No existe el stack $STACK_DIR"
    exit 1
  fi

  SUMMARY_LINES=()
  case "$TARGET" in
    aws) configure_aws ;;
    azure) configure_azure ;;
    gcp) configure_gcp ;;
    digitalocean) configure_digitalocean ;;
    huawei) configure_huawei ;;
    docker) configure_docker ;;
  esac

  run_validate

  say "Resumen"
  local line
  for line in "${SUMMARY_LINES[@]}"; do
    printf '  - %s\n' "$line"
  done

  local action
  action="$(choose_action)"

  case "$action" in
    1)
      ok "Configuración lista. Para desplegar después: ./scripts/deploy-web.sh $TARGET apply"
      ;;
    2)
      "$DEPLOY_SCRIPT" "$TARGET" plan
      printf '\n  Para aplicar el plan: ./scripts/deploy-web.sh %s apply\n' "$TARGET"
      ;;
    3)
      "$DEPLOY_SCRIPT" "$TARGET" apply
      printf '\n'
      for line in "${SUMMARY_LINES[@]}"; do
        printf '  - %s\n' "$line"
      done
      if [[ "$TARGET" == "docker" ]]; then
        printf '  Probá: curl -I http://localhost:%s/\n' "$DOCKER_PORT"
      else
        printf '  Salidas completas: ./scripts/deploy-web.sh %s output\n' "$TARGET"
      fi
      ;;
    4)
      local confirm
      confirm="$(ask_yes_no "¿Seguro que querés destruir la infraestructura de $TARGET?" "n")"
      if [[ "$confirm" == "s" ]]; then
        "$DEPLOY_SCRIPT" "$TARGET" destroy
      else
        ok "Destrucción cancelada."
      fi
      ;;
  esac

  say "Listo"
}

main "$@"
