locals {
  site_dir = var.site_dir != "" ? abspath(var.site_dir) : abspath("${path.module}/../../../../../web")
}

module "gcp" {
  source = "../../modules/gcp"

  source_dir    = local.site_dir
  project_id    = var.gcp_project_id
  bucket_name   = var.gcp_bucket_name
  location      = var.gcp_location
  domain_name   = var.domain_name
  force_destroy = var.force_destroy
  labels = {
    project    = "bruce-it-support-ia"
    managed_by = "terraform"
  }
}
