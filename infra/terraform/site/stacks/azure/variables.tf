variable "site_dir" {
  description = "Directorio con los archivos estáticos a publicar. Por defecto usa web/ del repositorio."
  type        = string
  default     = ""
}

variable "azure_resource_group_name" {
  description = "Nombre del resource group de Azure."
  type        = string
  default     = "rg-bruce-it-support-ia"
}

variable "azure_location" {
  description = "Región de Azure."
  type        = string
  default     = "eastus"
}

variable "azure_storage_account_name" {
  description = "Nombre globalmente único de la storage account (minúsculas y números, 3-24 caracteres)."
  type        = string
  default     = "bruceitsupportia"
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
  description = "Etiquetas adicionales para los recursos."
  type        = map(string)
  default     = {}
}
