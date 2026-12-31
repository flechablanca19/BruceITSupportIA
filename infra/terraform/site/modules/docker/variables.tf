variable "source_dir" {
  description = "Directorio local con los archivos estáticos a servir."
  type        = string
}

variable "container_name" {
  description = "Nombre del contenedor Docker local."
  type        = string
  default     = "bruce-it-support-ia-site"
}

variable "image" {
  description = "Imagen de Nginx a usar."
  type        = string
  default     = "nginx:1.27-alpine"
}

variable "host_port" {
  description = "Puerto local donde publicar el sitio."
  type        = number
  default     = 8080

  validation {
    condition     = var.host_port >= 1 && var.host_port <= 65535
    error_message = "host_port debe estar entre 1 y 65535."
  }
}

variable "bind_address" {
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
