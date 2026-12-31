output "bucket_name" {
  description = "Nombre del bucket S3."
  value       = aws_s3_bucket.site.bucket
}

output "bucket_arn" {
  description = "ARN del bucket S3."
  value       = aws_s3_bucket.site.arn
}

output "cloudfront_domain_name" {
  description = "Dominio de CloudFront."
  value       = aws_cloudfront_distribution.site.domain_name
}

output "cloudfront_distribution_id" {
  description = "ID de la distribución de CloudFront."
  value       = aws_cloudfront_distribution.site.id
}

output "website_url" {
  description = "URL pública del sitio."
  value       = local.use_custom_domain ? "https://${var.domain_name}/" : "https://${aws_cloudfront_distribution.site.domain_name}/"
}
