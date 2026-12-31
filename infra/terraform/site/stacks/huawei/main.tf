locals {
  site_dir = var.site_dir != "" ? abspath(var.site_dir) : abspath("${path.module}/../../../../../web")

  common_tags = merge(
    {
      Project   = "Bruce IT Support IA"
      ManagedBy = "Terraform"
    },
    var.tags,
  )
}

module "huawei" {
  source = "../../modules/huawei"

  source_dir    = local.site_dir
  bucket_name   = var.huawei_bucket_name
  region        = var.huawei_region
  force_destroy = var.force_destroy
  tags          = local.common_tags
}
