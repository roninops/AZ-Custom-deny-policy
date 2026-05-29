# Provider configuration details for Terraform
# About version constraints: https://developer.hashicorp.com/terraform/language/expressions/version-constraints
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.0" # "~>" indicates that only 4.x, i.e. patch and feature releases are allowed
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~>3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

provider "azuread" {
  tenant_id = var.tenant_id
}


