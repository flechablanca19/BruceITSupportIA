# Credenciales vía Application Default Credentials:
# GOOGLE_APPLICATION_CREDENTIALS apuntando a un service account JSON,
# o GOOGLE_CREDENTIALS con el JSON inline, o `gcloud auth application-default login`.

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}
