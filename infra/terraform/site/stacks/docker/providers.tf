# Proveedor Docker local. La conexión se toma de variables de entorno
# (ver .env.example):
#   DOCKER_HOST (por defecto unix:///var/run/docker.sock)
#   DOCKER_CONTEXT, DOCKER_TLS_VERIFY, DOCKER_CERT_PATH (opcionales)

provider "docker" {}
