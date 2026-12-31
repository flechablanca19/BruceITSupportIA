variable "source_dir" {
  description = "Directorio local con los archivos estáticos a subir."
  type        = string
}

variable "bucket_name" {
  description = "Nombre del Space."
  type        = string
}

variable "region" {
  description = "Región del Space (nyc3, ams3, sfo3, sgp1, fra1, etc.)."
  type        = string
  default     = "nyc3"
}

variable "custom_domain" {
  description = "Dominio personalizado opcional para el CDN."
  type        = string
  default     = ""
}

variable "cdn_certificate_name" {
  description = "Nombre del certificado SSL de DigitalOcean para el dominio personalizado del CDN."
  type        = string
  default     = ""
}

variable "enable_cdn" {
  description = "Crea un endpoint de CDN de DigitalOcean delante del Space."
  type        = bool
  default     = false
}

variable "force_destroy" {
  description = "Permite destruir el Space con contenido."
  type        = bool
  default     = false
}
