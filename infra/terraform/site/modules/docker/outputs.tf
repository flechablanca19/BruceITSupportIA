output "website_url" {
  description = "URL local del sitio servido por el contenedor."
  value       = "http://localhost:${var.host_port}/"
}

output "container_name" {
  description = "Nombre del contenedor Docker."
  value       = docker_container.site.name
}

output "container_id" {
  description = "ID del contenedor Docker."
  value       = docker_container.site.id
}

output "image" {
  description = "Imagen utilizada."
  value       = var.image
}
