variable "subscription_id" {
  type        = string
  description = "ID of the subscription where policies are deployed"
}

variable "tenant_id" {
  type        = string
  description = "ID of the Azure AD tenant"
  default     = "421c9c18-32c7-4250-84e0-c1626f963b1f"
}

variable "policy_effect" {
  type        = string
  description = "Effect for all policies — Audit under testing, Deny in production"
  default     = "Deny"
  validation {
    condition     = contains(["Audit", "Deny", "Disabled"], var.policy_effect)
    error_message = "Allowed values: Audit, Deny, Disabled."
  }
}

variable "maximum_cert_validity_months" {
  type        = number
  description = "Maximum allowed certificate validity in months (used by deny-keyvault-cert policy)"
  default     = 12
}

variable "allowed_tls_versions" {
  type        = list(string)
  description = "Allowed minimum TLS versions for Storage Accounts"
  default     = ["TLS1_2", "TLS1_3"]
}

data "azurerm_subscription" "current" {}
