#!/usr/bin/env bash
# =============================================================================
# Bruce IT Support IA · vista previa local de web/ sin Terraform
# -----------------------------------------------------------------------------
# Sirve el paquete web/ en local para probarlo antes de desplegar:
#   - motor "python": servidor estático con la stdlib de Python (sin dependencias)
#   - motor "docker": Nginx oficial con el mismo nginx.conf del módulo Docker
#                     (docker run directo, sin Terraform)
#   - motor "auto": usa python3 si está disponible; si no, Docker
#
# Por defecto escucha en 127.0.0.1:8080. Si el puerto está ocupado, busca el
# siguiente libre (salvo --estricto).
#
# Uso:
#   ./scripts/servir-web.sh [opciones]
# =============================================================================
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WEB_DIR="$ROOT_DIR/web"
NGINX_CONF="$ROOT_DIR/infra/terraform/site/modules/docker/nginx.conf"

HOST="127.0.0.1"
PORT="8080"
MOTOR="auto"
ABRIR="n"
ESTRICTO="n"
DOCKER_IMAGE="${WEB_PREVIEW_IMAGE:-nginx:1.27-alpine}"

say()  { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '  \033[32m[ok]\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m[aviso]\033[0m %s\n' "$*" >&2; }
err()  { printf '  \033[31m[error]\033[0m %s\n' "$*" >&2; }

usage() {
  cat <<'EOF'
Uso: scripts/servir-web.sh [opciones]

  -p, --puerto N     Puerto local (por defecto 8080; si está ocupado usa el siguiente libre)
  -H, --host DIR     Dirección de escucha (por defecto 127.0.0.1, solo local)
  -m, --motor M      python | docker | auto (por defecto auto)
      --abrir        Abrir el navegador al iniciar
      --estricto     Fallar si el puerto pedido está ocupado (no buscar otro)
  -h, --help         Mostrar esta ayuda

Ejemplos:
  ./scripts/servir-web.sh
  ./scripts/servir-web.sh --puerto 8081 --abrir
  ./scripts/servir-web.sh --motor docker --puerto 8080
EOF
}

die() { err "$*"; exit 1; }

puerto_ocupado() {
  local port="$1"
  (echo >"/dev/tcp/$HOST/$port") >/dev/null 2>&1
}

puerto_libre() {
  local port="$1"
  while (( port < 65535 )) && puerto_ocupado "$port"; do
    port=$((port + 1))
  done
  printf '%s' "$port"
}

abrir_navegador() {
  local url="$1"
  (
    sleep 1
    if command -v xdg-open >/dev/null 2>&1; then
      xdg-open "$url" >/dev/null 2>&1 || true
    elif command -v open >/dev/null 2>&1; then
      open "$url" >/dev/null 2>&1 || true
    elif command -v cmd.exe >/dev/null 2>&1; then
      cmd.exe /c start "$url" >/dev/null 2>&1 || true
    fi
  ) &
}

# ------------------------------------------------------------------ Argumentos
while [[ $# -gt 0 ]]; do
  case "$1" in
    -p|--puerto)
      [[ $# -ge 2 ]] || die "Falta el valor de $1"
      PORT="$2"; shift 2 ;;
    --puerto=*)
      PORT="${1#*=}"; shift ;;
    -H|--host)
      [[ $# -ge 2 ]] || die "Falta el valor de $1"
      HOST="$2"; shift 2 ;;
    --host=*)
      HOST="${1#*=}"; shift ;;
    -m|--motor)
      [[ $# -ge 2 ]] || die "Falta el valor de $1"
      MOTOR="$2"; shift 2 ;;
    --motor=*)
      MOTOR="${1#*=}"; shift ;;
    --abrir)
      ABRIR="s"; shift ;;
    --estricto)
      ESTRICTO="s"; shift ;;
    -h|--help)
      usage; exit 0 ;;
    *)
      err "Opción desconocida: $1"
      usage >&2
      exit 1 ;;
  esac
done

[[ -d "$WEB_DIR" ]] || die "No existe el paquete web en $WEB_DIR"
[[ -f "$WEB_DIR/index.html" ]] || die "No existe $WEB_DIR/index.html"
[[ "$PORT" =~ ^[1-9][0-9]*$ ]] && (( PORT >= 1 && PORT <= 65535 )) || die "Puerto inválido: $PORT"
[[ "$MOTOR" == "python" || "$MOTOR" == "docker" || "$MOTOR" == "auto" ]] || die "Motor inválido: $MOTOR (python|docker|auto)"

# ------------------------------------------------------------------ Elegir motor
if [[ "$MOTOR" == "auto" ]]; then
  if command -v python3 >/dev/null 2>&1; then
    MOTOR="python"
  elif command -v docker >/dev/null 2>&1; then
    MOTOR="docker"
  else
    die "No hay python3 ni docker disponibles para servir la web en local."
  fi
fi

if [[ "$MOTOR" == "python" ]]; then
  command -v python3 >/dev/null 2>&1 || die "Se pidió motor python pero no está instalado python3."
else
  command -v docker >/dev/null 2>&1 || die "Se pidió motor docker pero no está instalado docker."
  docker info >/dev/null 2>&1 || die "Docker no está activo. Iniciá el daemon o usá --motor python."
  [[ -f "$NGINX_CONF" ]] || die "No se encontró $NGINX_CONF"
fi

# ------------------------------------------------------------------ Puerto libre
if puerto_ocupado "$PORT"; then
  if [[ "$ESTRICTO" == "s" ]]; then
    die "El puerto $PORT está ocupado en $HOST."
  fi
  local_port="$(puerto_libre "$PORT")"
  warn "El puerto $PORT está ocupado; usando $local_port."
  PORT="$local_port"
fi

# ------------------------------------------------------------------ Inicio
DISPLAY_HOST="$HOST"
[[ "$HOST" == "0.0.0.0" || "$HOST" == "::" ]] && DISPLAY_HOST="127.0.0.1"
URL="http://${DISPLAY_HOST}:${PORT}/"

say "Vista previa local de Bruce IT Support IA (sin Terraform)"
printf '  Motor  : %s\n' "$MOTOR"
printf '  Carpeta: %s\n' "$WEB_DIR"
printf '  URL    : %s\n' "$URL"
printf '  One-pager: %sstartup-onepager.html\n' "$URL"
printf '  Detener: Ctrl+C\n'
if [[ "$ABRIR" == "s" ]]; then
  abrir_navegador "$URL"
fi

if [[ "$MOTOR" == "python" ]]; then
  exec python3 - "$WEB_DIR" "$HOST" "$PORT" <<'PY'
import functools
import http.server
import os
import sys

root, host, port = sys.argv[1], sys.argv[2], int(sys.argv[3])


class PreviewHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store, max-age=0")
        super().end_headers()

    def list_directory(self, path):
        self.send_error(404, "Directory listing disabled")
        return None

    def send_head(self):
        path = self.translate_path(self.path)
        raw = self.path.split("?", 1)[0]
        base = os.path.basename(raw.rstrip("/"))
        if not os.path.exists(path) and "." not in base:
            self.path = "/index.html"
        return super().send_head()


PreviewHandler.extensions_map.update({
    ".js": "text/javascript; charset=utf-8",
    ".css": "text/css; charset=utf-8",
    ".svg": "image/svg+xml",
    ".md": "text/markdown; charset=utf-8",
})

handler = functools.partial(PreviewHandler, directory=root)
server = http.server.ThreadingHTTPServer((host, port), handler)
try:
    server.serve_forever()
except KeyboardInterrupt:
    print("\nServidor local detenido.")
finally:
    server.server_close()
PY
else
  CONTAINER="bruce-web-preview-$$"
  exec docker run --rm --name "$CONTAINER" \
    -p "${HOST}:${PORT}:80" \
    -v "${WEB_DIR}:/usr/share/nginx/html:ro" \
    -v "${NGINX_CONF}:/etc/nginx/conf.d/default.conf:ro" \
    "$DOCKER_IMAGE"
fi
