locals {
  site_dir = var.site_dir != "" ? abspath(var.site_dir) : abspath("${path.module}/../../../../../web")
}

module "digitalocean" {
  source = "../../modules/digitalocean"

  source_dir           = local.site_dir
  bucket_name          = var.do_bucket_name
  region               = var.do_region
  custom_domain        = var.domain_name
  cdn_certificate_name = var.do_cdn_certificate_name
  enable_cdn           = var.enable_cdn
  force_destroy        = var.force_destroy
}
