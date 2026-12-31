variable "source_dir" {
  description = "Directorio local con los archivos estáticos a subir."
  type        = string
}

variable "project_id" {
  description = "ID del proyecto de GCP."
  type        = string
}

variable "bucket_name" {
  description = "Nombre globalmente único del bucket de Cloud Storage."
  type        = string
}

variable "location" {
  description = "Ubicación del bucket (US, EU, us-central1, etc.)."
  type        = string
  default     = "US"
}

variable "domain_name" {
  description = "Dominio personalizado opcional. Si se define, crea HTTPS Load Balancer + Cloud CDN con certificado administrado."
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Permite destruir el bucket con contenido."
  type        = bool
  default     = false
}

variable "labels" {
  description = "Etiquetas del bucket (claves y valores en minúsculas)."
  type        = map(string)
  default     = {}
}
