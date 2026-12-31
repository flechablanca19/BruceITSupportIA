output "resource_group_name" {
  description = "Resource group creado."
  value       = azurerm_resource_group.site.name
}

output "storage_account_name" {
  description = "Storage account creada."
  value       = azurerm_storage_account.site.name
}

output "website_url" {
  description = "URL HTTPS del static website."
  value       = azurerm_storage_account.site.primary_web_endpoint
}

output "cdn_endpoint_hostname" {
  description = "Hostname del CDN si enable_cdn está activo."
  value       = try(azurerm_cdn_endpoint.site[0].fqdn, null)
}
