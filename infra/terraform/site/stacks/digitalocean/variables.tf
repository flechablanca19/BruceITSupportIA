variable "site_dir" {
  description = "Directorio con los archivos estáticos a publicar. Por defecto usa web/ del repositorio."
  type        = string
  default     = ""
}

variable "do_region" {
  description = "Región de DigitalOcean Spaces (nyc3, ams3, sfo3, sgp1, fra1, etc.)."
  type        = string
  default     = "nyc3"
}

variable "do_bucket_name" {
  description = "Nombre del Space. Cambialo antes de desplegar."
  type        = string
  default     = "bruce-it-support-ia"
}

variable "domain_name" {
  description = "Dominio personalizado opcional para el CDN."
  type        = string
  default     = ""
}

variable "do_cdn_certificate_name" {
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
  description = "Permite destruir el Space con contenido al ejecutar terraform destroy."
  type        = bool
  default     = false
}
