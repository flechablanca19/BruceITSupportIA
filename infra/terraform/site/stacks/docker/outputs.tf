output "website_url" {
  description = "URL local del sitio servido por el contenedor."
  value       = module.docker.website_url
}

output "container_name" {
  description = "Nombre del contenedor Docker."
  value       = module.docker.container_name
}

output "container_id" {
  description = "ID del contenedor Docker."
  value       = module.docker.container_id
}

output "image" {
  description = "Imagen utilizada."
  value       = module.docker.image
}

output "site_dir" {
  description = "Directorio de archivos estáticos publicado."
  value       = local.site_dir
}
