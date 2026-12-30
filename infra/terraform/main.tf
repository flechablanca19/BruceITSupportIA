terraform {
  required_version = ">= 1.5.0"

  required_providers {
    openrouter = {
      source  = "OpenRouterTeam/openrouter"
      version = "0.3.392"
    }
  }
}

variable "openrouter_management_key" {
  description = "OpenRouter Management API key (sk-or-mgmt-...). Never commit a real value."
  type        = string
  sensitive   = true
  default     = ""
}

provider "openrouter" {
  api_key = var.openrouter_management_key
}

# Ejemplo de recursos (descomentar cuando exista una management key real):
#
# resource "openrouter_guardrail" "startup_default" {
#   name = "startup-default"
#   ...
# }
