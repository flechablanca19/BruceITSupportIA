output "bucket_name" {
  description = "Nombre del bucket de Cloud Storage."
  value       = google_storage_bucket.site.name
}

output "bucket_url" {
  description = "URL directa del bucket."
  value       = google_storage_bucket.site.self_link
}

output "load_balancer_ip" {
  description = "IP pública del Load Balancer si se configuró dominio personalizado."
  value       = try(google_compute_global_address.site[0].address, null)
}

output "website_url" {
  description = "URL pública del sitio."
  value       = local.create_lb ? "https://${var.domain_name}/" : "https://storage.googleapis.com/${google_storage_bucket.site.name}/index.html"
}
