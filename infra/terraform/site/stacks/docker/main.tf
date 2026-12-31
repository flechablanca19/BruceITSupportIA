locals {
  site_dir = var.site_dir != "" ? abspath(var.site_dir) : abspath("${path.module}/../../../../../web")
}

module "docker" {
  source = "../../modules/docker"

  source_dir     = local.site_dir
  container_name = var.docker_container_name
  image          = var.docker_image
  host_port      = var.docker_host_port
  bind_address   = var.docker_bind_address
  restart_policy = var.restart_policy
}
