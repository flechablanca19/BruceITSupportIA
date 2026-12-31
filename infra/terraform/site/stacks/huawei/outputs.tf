output "website_url" {
  description = "URL HTTPS del sitio en el dominio por defecto del bucket OBS."
  value       = module.huawei.website_url
}

output "static_website_endpoint" {
  description = "Endpoint de static website hosting de OBS."
  value       = module.huawei.static_website_endpoint
}

output "bucket_name" {
  description = "Nombre del bucket OBS."
  value       = module.huawei.bucket_name
}

output "site_dir" {
  description = "Directorio de archivos estáticos publicado."
  value       = local.site_dir
}
