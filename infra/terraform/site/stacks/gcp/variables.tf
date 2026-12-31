variable "site_dir" {
  description = "Directorio con los archivos estáticos a publicar. Por defecto usa web/ del repositorio."
  type        = string
  default     = ""
}

variable "gcp_project_id" {
  description = "ID del proyecto de GCP."
  type        = string

  validation {
    condition     = length(trimspace(var.gcp_project_id)) > 0
    error_message = "gcp_project_id es obligatorio para desplegar en Google Cloud."
  }
}

variable "gcp_region" {
  description = "Región de GCP para el provider."
  type        = string
  default     = "us-central1"
}

variable "gcp_location" {
  description = "Ubicación del bucket de Cloud Storage (US, EU, us-central1, etc.)."
  type        = string
  default     = "US"
}

variable "gcp_bucket_name" {
  description = "Nombre globalmente único del bucket de GCS. Cambialo antes de desplegar."
  type        = string
  default     = "bruce-it-support-ia-site"
}

variable "domain_name" {
  description = "Dominio personalizado opcional. Si se define, crea HTTPS Load Balancer + Cloud CDN con certificado administrado."
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Permite destruir el bucket con contenido al ejecutar terraform destroy."
  type        = bool
  default     = false
}
