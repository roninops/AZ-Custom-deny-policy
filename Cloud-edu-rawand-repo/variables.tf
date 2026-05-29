variable "tenant_id" {
  type        = string
  description = "ID of the tenant targeted by the infrastructure"
  default     = "421c9c18-32c7-4250-84e0-c1626f963b1f" # RegionH tenant
}

variable "location" {
  type        = string
  description = "Data center location for the deployed infrastructure"
  default = "swedencentral"

}


variable "subscription_id" {
  type        = string
  description = "ID of the subscription targeted by the infrastructure"
}

variable "tags" {
  type        = map(string)
  description = "default tags for all resources"
  default = {
    "Billing_ContactEmail" = "contact.email@regionh.dk"
    "Billing_CostCenter"   = "1111 222 333 444"
    "Solution_OwnerEmail"  = "cloud.center-for-it-og-medicoteknologi@regionh.dk" # "systemejer"
    "Ops_Spec"             = "Terraform"
    "Ops_Repo"             = "https://github.com/regionh/<your_repo_here>"
    "Ops_StartDate"        = "0004-01-01 BC" # approximate Jesus DOB
  }
}

variable "env" {
  type        = string
  description = "shortest form environment descriptor for example SB or P"
  # no default value means that this variable is only set by the contents of the
  # parameters.json and terraform.tfvars.baseline files
}


variable "string_variable" {
  type        = string
  description = "Example of a variable of type string"
  validation {
    condition     = length(var.string_variable) > 3 && length(var.string_variable) < 24 && (substr(var.string_variable, -3, -1) == "dls")
    error_message = "Data lake storage account names must be 3-24 characters in length and end with \"dls\"."
  }
}

variable "bool_variable" {
  type        = bool
  description = "Example of a variable of type bool"
}

variable "number_variable" {
  type        = number
  description = "Example of a variable of type int"
}

variable "list_variable" {
  type        = list(string)
  description = "Example of a variable of type list(string)"
}

variable "rg_name" {
  type        = string
  description = "Name of base rg"
}

variable "vm_admin_username" {
  type        = string
  description = "Local administrator username for the Windows VM"
  default     = "AdminUser"
}

variable "vm_admin_password" {
  type        = string
  description = "Local administrator password for the Windows VM — override via parameters.json i produktion"
  sensitive   = true
  default     = "SbTestVm-2026!"
}




