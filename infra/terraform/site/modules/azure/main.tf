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

resource "azurerm_resource_group" "site" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_storage_account" "site" {
  name                       = var.storage_account_name
  resource_group_name        = azurerm_resource_group.site.name
  location                   = azurerm_resource_group.site.location
  account_tier               = "Standard"
  account_replication_type   = "LRS"
  account_kind               = "StorageV2"
  min_tls_version            = "TLS1_2"
  https_traffic_only_enabled = true

  tags = var.tags
}

# Habilita el static website en el contenedor especial $web.
resource "azurerm_storage_account_static_website" "site" {
  storage_account_id = azurerm_storage_account.site.id
  index_document     = "index.html"
  error_404_document = "index.html"
}

# Contenedor $web creado automáticamente al habilitar el static website.
data "azurerm_storage_container" "web" {
  name                 = "$web"
  storage_account_name = azurerm_storage_account.site.name
  depends_on           = [azurerm_storage_account_static_website.site]
}

# Los archivos se suben al contenedor $web.
resource "azurerm_storage_blob" "site" {
  for_each = local.files

  name                 = each.value
  storage_container_id = data.azurerm_storage_container.web.id
  type                 = "Block"
  source               = "${var.source_dir}/${each.value}"

  content_type = lookup(
    local.mime_types,
    lower(try(regex("\\.[^./]+$", each.value), "")),
    "application/octet-stream",
  )
}

# ---------------------------------------------------------------------------
# CDN opcional (endpoint por defecto *.azureedge.net)
# ---------------------------------------------------------------------------
resource "azurerm_cdn_profile" "site" {
  count = var.enable_cdn ? 1 : 0

  name                = "${var.storage_account_name}-cdn"
  location            = "global"
  resource_group_name = azurerm_resource_group.site.name
  sku                 = var.cdn_sku
  tags                = var.tags
}

resource "azurerm_cdn_endpoint" "site" {
  count = var.enable_cdn ? 1 : 0

  name                = "${var.storage_account_name}-endpoint"
  profile_name        = azurerm_cdn_profile.site[0].name
  location            = "global"
  resource_group_name = azurerm_resource_group.site.name
  tags                = var.tags

  origin_host_header = azurerm_storage_account.site.primary_web_host

  origin {
    name      = "storage"
    host_name = azurerm_storage_account.site.primary_web_host
  }
}
