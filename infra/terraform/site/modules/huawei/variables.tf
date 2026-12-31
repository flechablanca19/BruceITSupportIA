variable "source_dir" {
  description = "Directorio local con los archivos estáticos a subir."
  type        = string
}

variable "bucket_name" {
  description = "Nombre globalmente único del bucket OBS."
  type        = string
}

variable "region" {
  description = "Región de Huawei Cloud (usada para construir las URLs de salida)."
  type        = string
  default     = "la-north-2"
}

variable "force_destroy" {
  description = "Permite destruir el bucket con contenido."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Etiquetas del bucket."
  type        = map(string)
  default     = {}
}
