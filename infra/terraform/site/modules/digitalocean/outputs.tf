output "bucket_name" {
  description = "Nombre del Space."
  value       = digitalocean_spaces_bucket.site.name
}

output "bucket_domain_name" {
  description = "Dominio por defecto del Space."
  value       = digitalocean_spaces_bucket.site.bucket_domain_name
}

output "cdn_endpoint" {
  description = "Endpoint del CDN si enable_cdn está activo."
  value       = try(digitalocean_cdn.site[0].endpoint, null)
}

output "website_url" {
  description = "URL pública del sitio."
  value       = "https://${digitalocean_spaces_bucket.site.bucket_domain_name}/index.html"
}
