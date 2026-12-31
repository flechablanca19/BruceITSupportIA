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

module "aws" {
  source = "../../modules/aws"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  source_dir          = local.site_dir
  bucket_name         = var.aws_bucket_name
  domain_name         = var.domain_name
  route53_zone_id     = var.aws_route53_zone_id
  acm_certificate_arn = var.aws_certificate_arn
  force_destroy       = var.force_destroy
  enable_versioning   = var.enable_versioning
  price_class         = var.price_class
  tags                = local.common_tags
}
