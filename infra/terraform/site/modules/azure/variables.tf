variable "source_dir" {
  description = "Directorio local con los archivos estáticos a subir."
  type        = string
}

variable "resource_group_name" {
  description = "Nombre del resource group."
  type        = string
}

variable "location" {
  description = "Región de Azure."
  type        = string
  default     = "eastus"
}

variable "storage_account_name" {
  description = "Nombre globalmente único de la storage account (minúsculas y números, 3-24 caracteres)."
  type        = string
}

variable "enable_cdn" {
  description = "Crea un Azure CDN clásico delante del static website."
  type        = bool
  default     = false
}

variable "cdn_sku" {
  description = "SKU del CDN de Azure."
  type        = string
  default     = "Standard_Microsoft"
}

variable "tags" {
  description = "Etiquetas para los recursos."
  type        = map(string)
  default     = {}
}
