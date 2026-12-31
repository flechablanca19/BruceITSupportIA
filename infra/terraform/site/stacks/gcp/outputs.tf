output "website_url" {
  description = "URL pública del sitio en GCP (bucket o dominio personalizado)."
  value       = module.gcp.website_url
}

output "bucket_name" {
  description = "Nombre del bucket de Cloud Storage."
  value       = module.gcp.bucket_name
}

output "bucket_url" {
  description = "URL directa del bucket."
  value       = module.gcp.bucket_url
}

output "load_balancer_ip" {
  description = "IP pública del Load Balancer si se configuró dominio personalizado."
  value       = module.gcp.load_balancer_ip
}

output "site_dir" {
  description = "Directorio de archivos estáticos publicado."
  value       = local.site_dir
}
