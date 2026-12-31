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

  create_lb = var.domain_name != ""

  # Los nombres de recursos de Compute solo admiten minúsculas, números y guiones.
  name_prefix = trim(
    substr(
      replace(replace(lower(var.bucket_name), ".", "-"), "_", "-"),
      0,
      40,
    ),
    "-",
  )
}

# ---------------------------------------------------------------------------
# Bucket de Cloud Storage con website hosting y lectura pública
# ---------------------------------------------------------------------------
resource "google_storage_bucket" "site" {
  name                        = var.bucket_name
  project                     = var.project_id
  location                    = var.location
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = var.force_destroy
  labels                      = var.labels

  website {
    main_page_suffix = "index.html"
    not_found_page   = "index.html"
  }

  cors {
    origin          = ["*"]
    method          = ["GET", "HEAD", "OPTIONS"]
    response_header = ["Content-Type"]
    max_age_seconds = 3600
  }
}

resource "google_storage_bucket_iam_member" "public" {
  bucket = google_storage_bucket.site.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

resource "google_storage_bucket_object" "site" {
  for_each = local.files

  name   = each.value
  bucket = google_storage_bucket.site.name
  source = "${var.source_dir}/${each.value}"

  content_type = lookup(
    local.mime_types,
    lower(try(regex("\\.[^./]+$", each.value), "")),
    "application/octet-stream",
  )

  cache_control  = endswith(each.value, ".html") ? "public, max-age=0, must-revalidate" : "public, max-age=86400"
  detect_md5hash = filemd5("${var.source_dir}/${each.value}")
}

# ---------------------------------------------------------------------------
# HTTPS Load Balancer + Cloud CDN opcional (solo con dominio personalizado)
# ---------------------------------------------------------------------------
resource "google_compute_global_address" "site" {
  count = local.create_lb ? 1 : 0

  name    = "${local.name_prefix}-lb-ip"
  project = var.project_id
}

resource "google_compute_backend_bucket" "site" {
  count = local.create_lb ? 1 : 0

  name        = "${local.name_prefix}-backend"
  bucket_name = google_storage_bucket.site.name
  enable_cdn  = true
  project     = var.project_id
}

resource "google_compute_url_map" "site" {
  count = local.create_lb ? 1 : 0

  name            = "${local.name_prefix}-urlmap"
  default_service = google_compute_backend_bucket.site[0].id
  project         = var.project_id
}

resource "google_compute_managed_ssl_certificate" "site" {
  count = local.create_lb ? 1 : 0

  name    = "${local.name_prefix}-cert"
  project = var.project_id

  managed {
    domains = [var.domain_name]
  }
}

resource "google_compute_target_https_proxy" "site" {
  count = local.create_lb ? 1 : 0

  name             = "${local.name_prefix}-https-proxy"
  url_map          = google_compute_url_map.site[0].id
  ssl_certificates = [google_compute_managed_ssl_certificate.site[0].id]
  project          = var.project_id
}

resource "google_compute_global_forwarding_rule" "site" {
  count = local.create_lb ? 1 : 0

  name                  = "${local.name_prefix}-https"
  target                = google_compute_target_https_proxy.site[0].id
  port_range            = "443"
  ip_address            = google_compute_global_address.site[0].address
  load_balancing_scheme = "EXTERNAL_MANAGED"
  project               = var.project_id
}
