# Credenciales vía variables de entorno estándar de AzureRM:
# ARM_CLIENT_ID, ARM_CLIENT_SECRET, ARM_TENANT_ID, ARM_SUBSCRIPTION_ID
# (o Azure CLI / Managed Identity / OIDC).

provider "azurerm" {
  features {}
}
