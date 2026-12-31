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

resource "huaweicloud_obs_bucket" "site" {
  bucket        = var.bucket_name
  acl           = "public-read"
  force_destroy = var.force_destroy
  tags          = var.tags

  website {
    index_document = "index.html"
    error_document = "index.html"
  }
}

resource "huaweicloud_obs_bucket_object" "site" {
  for_each = local.files

  bucket = huaweicloud_obs_bucket.site.bucket
  key    = each.value
  source = "${var.source_dir}/${each.value}"
  acl    = "public-read"
  etag   = filemd5("${var.source_dir}/${each.value}")

  content_type = lookup(
    local.mime_types,
    lower(try(regex("\\.[^./]+$", each.value), "")),
    "application/octet-stream",
  )
}
