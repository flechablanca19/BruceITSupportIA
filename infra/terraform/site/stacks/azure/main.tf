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

module "azure" {
  source = "../../modules/azure"

  source_dir           = local.site_dir
  resource_group_name  = var.azure_resource_group_name
  location             = var.azure_location
  storage_account_name = var.azure_storage_account_name
  enable_cdn           = var.enable_cdn
  cdn_sku              = var.cdn_sku
  tags                 = local.common_tags
}
