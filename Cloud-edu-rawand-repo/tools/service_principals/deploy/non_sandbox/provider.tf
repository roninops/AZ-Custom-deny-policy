terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~>3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "f2a7dfca-4224-42db-a53d-3a008b18164a"
  tenant_id       = "421c9c18-32c7-4250-84e0-c1626f963b1f"
}
