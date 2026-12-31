#!/usr/bin/env bash
# Despliegue de la web estática de Bruce IT Support IA en múltiples nubes
# o en local con Docker.
#
# Uso:
#   scripts/deploy-web.sh <aws|azure|gcp|digitalocean|huawei|docker|all> [validate|plan|apply|destroy|output]
#
# Las credenciales se pasan por variables de entorno o por el archivo .env
# de cada stack (infra/terraform/site/stacks/<destino>/.env, ignorado por git;
# plantilla en .env.example). Variables TF_VAR_* y terraform.tfvars de cada
# stack también se respetan.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_SITE_DIR="$ROOT_DIR/infra/terraform/site"
STACKS_DIR="$TF_SITE_DIR/stacks"
CLOUD="${1:-aws}"
ACTION="${2:-plan}"

ALL_TARGETS=(aws azure gcp digitalocean huawei docker)

usage() {
  cat <<'EOF'
Uso: scripts/deploy-web.sh <destino> [acción]

  destino : aws | azure | gcp | digitalocean | huawei | docker | all
            (docker publica el sitio en local con Nginx)
  acción  : validate (formato + validación, sin credenciales) |
            plan (por defecto) | apply | destroy | output

Ejemplos:
  scripts/deploy-web.sh aws plan
  scripts/deploy-web.sh huawei apply
  scripts/deploy-web.sh docker apply
  scripts/deploy-web.sh all validate
  scripts/deploy-web.sh digitalocean destroy

El script ejecuta Terraform en infra/terraform/site/stacks/<destino> y carga
automáticamente stacks/<destino>/.env si existe (ver .env.example de cada stack).
EOF
}

# Carga KEY=VALUE de un archivo .env sin pisar variables ya definidas en la
# shell (así CI/secretos o export manuales tienen prioridad).
load_env_file() {
  local file="$1"
  local line key value

  [[ -f "$file" ]] || return 0

  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    # Quitar espacios iniciales
    line="${line#"${line%%[![:space:]]*}"}"

    [[ -z "$line" || "$line" == \#* ]] && continue
    [[ "$line" == export\ * ]] && line="${line#export }"
    [[ "$line" == *=* ]] || continue

    key="${line%%=*}"
    value="${line#*=}"

    # Quitar espacios alrededor de la clave
    key="${key//[[:space:]]/}"

    # Quitar comillas envolventes opcionales
    if [[ "$value" =~ ^\"(.*)\"$ ]]; then
      value="${BASH_REMATCH[1]}"
    elif [[ "$value" =~ ^\'(.*)\'$ ]]; then
      value="${BASH_REMATCH[1]}"
    fi

    if [[ -z "${!key:-}" && -n "$value" ]]; then
      export "$key=$value"
    fi
  done < "$file"
}

if [[ "$CLOUD" == "-h" || "$CLOUD" == "--help" ]]; then
  usage
  exit 0
fi

case "$CLOUD" in
  aws|azure|gcp|digitalocean|huawei|docker) TARGETS=("$CLOUD") ;;
  all) TARGETS=("${ALL_TARGETS[@]}") ;;
  *)
    echo "Destino inválido: $CLOUD" >&2
    usage >&2
    exit 1
    ;;
esac

case "$ACTION" in
  validate|plan|apply|destroy|output) ;;
  *)
    echo "Acción inválida: $ACTION" >&2
    usage >&2
    exit 1
    ;;
esac

if ! command -v terraform >/dev/null 2>&1; then
  echo "Error: Terraform no está instalado. Instalalo desde https://developer.hashicorp.com/terraform/install" >&2
  exit 1
fi

if [[ ! -d "$STACKS_DIR" ]]; then
  echo "Error: no se encontró $STACKS_DIR" >&2
  exit 1
fi

if [[ "$ACTION" == "validate" ]]; then
  echo "==> Validando formato Terraform"
  terraform -chdir="$TF_SITE_DIR" fmt -check -recursive
fi

for target in "${TARGETS[@]}"; do
  # Cada destino corre en un subshell para que el .env de un proveedor no se
  # filtre a los demás cuando se ejecuta "all".
  (
    stack_dir="$STACKS_DIR/$target"
    if [[ ! -d "$stack_dir" ]]; then
      echo "Error: no existe el stack $stack_dir" >&2
      exit 1
    fi

    env_file="$stack_dir/.env"
    load_env_file "$env_file"
    if [[ ! -f "$env_file" && ( "$ACTION" == "plan" || "$ACTION" == "apply" || "$ACTION" == "destroy" ) ]]; then
      echo "Aviso: [$target] no existe $env_file; se usan variables de entorno de la shell (plantilla: $stack_dir/.env.example)" >&2
    fi

    echo "==> [$target] terraform $ACTION"

    if [[ "$ACTION" == "validate" ]]; then
      terraform -chdir="$stack_dir" init -backend=false -input=false -no-color
      terraform -chdir="$stack_dir" validate -no-color
    elif [[ "$ACTION" == "output" ]]; then
      terraform -chdir="$stack_dir" output -no-color
    else
      terraform -chdir="$stack_dir" init -input=false -no-color

      case "$ACTION" in
        plan)
          terraform -chdir="$stack_dir" plan -input=false -no-color -out=tfplan
          ;;
        apply)
          terraform -chdir="$stack_dir" apply -input=false -auto-approve -no-color
          echo "==> [$target] Salidas:"
          terraform -chdir="$stack_dir" output -no-color
          ;;
        destroy)
          terraform -chdir="$stack_dir" destroy -input=false -auto-approve -no-color
          ;;
      esac
    fi
  ) || exit $?
done

echo "==> Listo ($CLOUD / $ACTION)"
