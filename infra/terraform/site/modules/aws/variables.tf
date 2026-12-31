variable "source_dir" {
  description = "Directorio local con los archivos estáticos a subir."
  type        = string
}

variable "bucket_name" {
  description = "Nombre globalmente único del bucket S3."
  type        = string
}

variable "domain_name" {
  description = "Dominio personalizado opcional."
  type        = string
  default     = ""
}

variable "route53_zone_id" {
  description = "Hosted zone de Route 53 para validar el certificado ACM y crear el registro alias."
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "ARN de certificado ACM en us-east-1 ya validado."
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Permite destruir el bucket con contenido."
  type        = bool
  default     = false
}

variable "enable_versioning" {
  description = "Activa versionado del bucket S3."
  type        = bool
  default     = false
}

variable "price_class" {
  description = "Clase de precio de CloudFront."
  type        = string
  default     = "PriceClass_100"
}

variable "tags" {
  description = "Etiquetas para los recursos."
  type        = map(string)
  default     = {}
}
