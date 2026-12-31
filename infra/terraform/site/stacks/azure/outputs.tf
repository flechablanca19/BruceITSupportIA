output "website_url" {
  description = "URL HTTPS del static website de Azure Storage."
  value       = module.azure.website_url
}

output "resource_group_name" {
  description = "Resource group creado."
  value       = module.azure.resource_group_name
}

output "storage_account_name" {
  description = "Storage account creada."
  value       = module.azure.storage_account_name
}

output "cdn_endpoint_hostname" {
  description = "Hostname del CDN si enable_cdn está activo."
  value       = module.azure.cdn_endpoint_hostname
}

output "site_dir" {
  description = "Directorio de archivos estáticos publicado."
  value       = local.site_dir
}
