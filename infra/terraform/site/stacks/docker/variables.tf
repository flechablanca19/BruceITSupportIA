variable "site_dir" {
  description = "Directorio con los archivos estáticos a publicar. Por defecto usa web/ del repositorio."
  type        = string
  default     = ""
}

variable "docker_container_name" {
  description = "Nombre del contenedor Docker local."
  type        = string
  default     = "bruce-it-support-ia-site"
}

variable "docker_image" {
  description = "Imagen de Nginx a usar."
  type        = string
  default     = "nginx:1.27-alpine"
}

variable "docker_host_port" {
  description = "Puerto local donde publicar el sitio."
  type        = number
  default     = 8080

  validation {
    condition     = var.docker_host_port >= 1 && var.docker_host_port <= 65535
    error_message = "docker_host_port debe estar entre 1 y 65535."
  }
}

variable "docker_bind_address" {
  description = "Dirección local donde escuchar (127.0.0.1 solo local; 0.0.0.0 expone en la red)."
  type        = string
  default     = "127.0.0.1"
}

variable "restart_policy" {
  description = "Política de reinicio del contenedor."
  type        = string
  default     = "unless-stopped"

  validation {
    condition     = contains(["no", "on-failure", "always", "unless-stopped"], var.restart_policy)
    error_message = "restart_policy debe ser no, on-failure, always o unless-stopped."
  }
}
