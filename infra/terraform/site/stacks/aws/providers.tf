# Credenciales vía variables de entorno estándar de AWS:
# AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, AWS_SESSION_TOKEN (o perfil/OIDC).

provider "aws" {
  region = var.aws_region
}

# ACM para CloudFront debe residir en us-east-1.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}
