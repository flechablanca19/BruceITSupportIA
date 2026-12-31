variable "site_dir" {
  description = "Directorio con los archivos estáticos a publicar. Por defecto usa web/ del repositorio."
  type        = string
  default     = ""
}

variable "huawei_region" {
  description = "Región de Huawei Cloud (la-north-2, cn-north-4, ap-southeast-1, etc.)."
  type        = string
  default     = "la-north-2"
}

variable "huawei_bucket_name" {
  description = "Nombre globalmente único del bucket OBS. Cambialo antes de desplegar."
  type        = string
  default     = "bruce-it-support-ia-site"
}

variable "force_destroy" {
  description = "Permite destruir el bucket con contenido al ejecutar terraform destroy."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Etiquetas adicionales para el bucket."
  type        = map(string)
  default     = {}
}
