# Credenciales vía variables de entorno de Huawei Cloud:
# HUAWEICLOUD_ACCESS_KEY, HUAWEICLOUD_SECRET_KEY,
# HUAWEICLOUD_PROJECT_NAME (o HUAWEICLOUD_PROJECT_ID) y HUAWEICLOUD_REGION.

provider "huaweicloud" {
  region = var.huawei_region
}
