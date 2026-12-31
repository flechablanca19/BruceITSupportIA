output "website_url" {
  description = "URL pública del sitio en AWS (CloudFront o dominio personalizado)."
  value       = module.aws.website_url
}

output "bucket_name" {
  description = "Nombre del bucket S3."
  value       = module.aws.bucket_name
}

output "cloudfront_domain_name" {
  description = "Dominio de CloudFront."
  value       = module.aws.cloudfront_domain_name
}

output "cloudfront_distribution_id" {
  description = "ID de la distribución de CloudFront."
  value       = module.aws.cloudfront_distribution_id
}

output "site_dir" {
  description = "Directorio de archivos estáticos publicado."
  value       = local.site_dir
}
