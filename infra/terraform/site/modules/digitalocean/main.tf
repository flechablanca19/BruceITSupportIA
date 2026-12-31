locals {
  all_files = fileset(var.source_dir, "**")
  files = toset([
    for f in local.all_files : f
    if !startswith(f, ".") && f != "README.md" && f != ".htaccess" && f != ".gitignore"
  ])

  mime_types = {
    ".html"  = "text/html; charset=utf-8"
    ".css"   = "text/css; charset=utf-8"
    ".js"    = "application/javascript; charset=utf-8"
    ".json"  = "application/json; charset=utf-8"
    ".svg"   = "image/svg+xml"
    ".png"   = "image/png"
    ".jpg"   = "image/jpeg"
    ".jpeg"  = "image/jpeg"
    ".webp"  = "image/webp"
    ".ico"   = "image/x-icon"
    ".txt"   = "text/plain; charset=utf-8"
    ".xml"   = "application/xml; charset=utf-8"
    ".md"    = "text/markdown; charset=utf-8"
    ".woff2" = "font/woff2"
  }
}

resource "digitalocean_spaces_bucket" "site" {
  name          = var.bucket_name
  region        = var.region
  acl           = "public-read"
  force_destroy = var.force_destroy
}

resource "digitalocean_spaces_bucket_object" "site" {
  for_each = local.files

  bucket = digitalocean_spaces_bucket.site.name
  region = var.region
  key    = each.value
  source = "${var.source_dir}/${each.value}"
  content_type = lookup(
    local.mime_types,
    lower(try(regex("\\.[^./]+$", each.value), "")),
    "application/octet-stream",
  )
  acl  = "public-read"
  etag = filemd5("${var.source_dir}/${each.value}")
}

resource "digitalocean_cdn" "site" {
  count = var.enable_cdn ? 1 : 0

  origin           = digitalocean_spaces_bucket.site.bucket_domain_name
  custom_domain    = var.custom_domain != "" ? var.custom_domain : null
  certificate_name = var.custom_domain != "" && var.cdn_certificate_name != "" ? var.cdn_certificate_name : null
  ttl              = 3600
}
