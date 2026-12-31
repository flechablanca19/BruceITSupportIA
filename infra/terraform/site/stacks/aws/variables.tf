variable "site_dir" {
  description = "Directorio con los archivos estáticos a publicar. Por defecto usa web/ del repositorio."
  type        = string
  default     = ""
}

variable "aws_region" {
  description = "Región de AWS para el bucket S3."
  type        = string
  default     = "us-east-1"
}

variable "aws_bucket_name" {
  description = "Nombre globalmente único del bucket S3. Cambialo antes de desplegar."
  type        = string
  default     = "bruce-it-support-ia-site"
}

variable "domain_name" {
  description = "Dominio personalizado opcional (ej.: www.ejemplo.com)."
  type        = string
  default     = ""
}

variable "aws_route53_zone_id" {
  description = "Hosted zone de Route 53 para emitir el certificado ACM y crear el alias DNS."
  type        = string
  default     = ""
}

variable "aws_certificate_arn" {
  description = "ARN de un certificado ACM en us-east-1 ya validado. Si se omite y hay route53_zone_id, se crea uno."
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Permite destruir el bucket con contenido al ejecutar terraform destroy."
  type        = bool
  default     = false
}

variable "enable_versioning" {
  description = "Activa versionado del bucket S3."
  type        = bool
  default     = false
}

variable "price_class" {
  description = "Clase de precio de CloudFront (PriceClass_100, PriceClass_200, PriceClass_All)."
  type        = string
  default     = "PriceClass_100"
}

variable "tags" {
  description = "Etiquetas adicionales para los recursos."
  type        = map(string)
  default     = {}
}
