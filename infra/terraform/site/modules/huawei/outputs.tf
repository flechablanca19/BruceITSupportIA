output "bucket_name" {
  description = "Nombre del bucket OBS."
  value       = huaweicloud_obs_bucket.site.bucket
}

output "website_url" {
  description = "URL HTTPS del objeto index.html en el dominio por defecto del bucket OBS."
  value       = "https://${huaweicloud_obs_bucket.site.bucket}.obs.${var.region}.myhuaweicloud.com/index.html"
}

output "static_website_endpoint" {
  description = "Endpoint de static website hosting de OBS."
  value       = "http://${huaweicloud_obs_bucket.site.bucket}.obs-website.${var.region}.myhuaweicloud.com/index.html"
}
