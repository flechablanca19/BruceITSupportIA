# Imagen oficial de Nginx; se reutiliza si ya está descargada.
resource "docker_image" "nginx" {
  name         = var.image
  keep_locally = true
}

# Sirve la carpeta web/ en solo lectura con la configuración de nginx.conf
# (fallback a index.html para rutas del sitio estático).
resource "docker_container" "site" {
  name    = var.container_name
  image   = docker_image.nginx.image_id
  restart = var.restart_policy

  ports {
    ip       = var.bind_address
    internal = 80
    external = var.host_port
  }

  volumes {
    container_path = "/usr/share/nginx/html"
    host_path      = var.source_dir
    read_only      = true
  }

  volumes {
    container_path = "/etc/nginx/conf.d/default.conf"
    host_path      = abspath("${path.module}/nginx.conf")
    read_only      = true
  }
}
