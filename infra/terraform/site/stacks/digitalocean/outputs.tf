output "website_url" {
  description = "URL pública del sitio en DigitalOcean Spaces."
  value       = module.digitalocean.website_url
}

output "bucket_name" {
  description = "Nombre del Space."
  value       = module.digitalocean.bucket_name
}

output "bucket_domain_name" {
  description = "Dominio por defecto del Space."
  value       = module.digitalocean.bucket_domain_name
}

output "cdn_endpoint" {
  description = "Endpoint del CDN si enable_cdn está activo."
  value       = module.digitalocean.cdn_endpoint
}

output "site_dir" {
  description = "Directorio de archivos estáticos publicado."
  value       = local.site_dir
}
